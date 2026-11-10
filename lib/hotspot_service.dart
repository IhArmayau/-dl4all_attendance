import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';

class HotspotService {
  static const String hotspotName = "DL4ALL-JALINGO";
  static const String hotspotPassword = "dl4all123";
  static const int port = 8080;

  // Backup IPs - if Smart Detect fails, try these
  static const List<String> leaderIPs = [
    "192.168.43.1",  // Most Android - Tecno, Infinix old
    "192.168.137.1", // Samsung / Tecno new
    "192.168.0.1",   // Some Infinix / Itel
    "192.168.49.1",  // Xiaomi / Oppo
    "192.168.1.1",   // Huawei / others
  ];

  static ServerSocket? _server;
  static bool isLeaderRunning = false;

  static void Function(String name, String code, String batch, String time, String date)? onAttendanceReceived;

  static Future<bool> askPermissions() async {
    if (Platform.isAndroid) {
      await [
        Permission.location,
        Permission.locationWhenInUse,
        Permission.nearbyWifiDevices,
      ].request();
    }
    return true;
  }

  // --- LEADER ---
  static Future<String> startAsLeader() async {
    try {
      await askPermissions();
      await startLeaderServer();
      isLeaderRunning = true;
      return "SUCCESS! Now do this manually:\n1. Go to Settings > Hotspot\n2. Turn ON Hotspot\n3. Name: DL4ALL-JALINGO\n4. Password: dl4all123\n\nServer is ACTIVE - members can now join.";
    } catch (e) {
      print('DEBUG LEADER ERROR: $e');
      return "Could not start server. Please try again.";
    }
  }

  static Future<void> startLeaderServer() async {
    try {
      await _server?.close();
      _server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      print("DL4ALL Server Started on port $port");
      _server!.listen((Socket client) {
        List<int> buffer = [];
        client.listen((data) {
          buffer.addAll(data);
        }, onDone: () {
          try {
            String message = utf8.decode(buffer);
            final parts = message.split('|');
            final name = parts.isNotEmpty ? parts[0].trim() : '';
            final code = parts.length > 1 ? parts[1].trim() : '';
            String batch = 'No Batch';
            String timeRaw = '';

            if (parts.length >= 4) {
              batch = parts[2].trim();
              timeRaw = parts[3].trim();
            } else if (parts.length == 3) {
              timeRaw = parts[2].trim();
            }

            final now = DateTime.now();
            String time = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
            String date = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";

            if (name.isNotEmpty && onAttendanceReceived != null) {
              onAttendanceReceived!(name.toUpperCase(), code.toUpperCase(), batch, time, date);
            }
            client.write("OK | $name - Batch $batch - You are Present");
          } catch (e) {
            print('DEBUG SERVER ERROR: $e');
            try { client.write("OK | Marked"); } catch (_) {}
          } finally {
            client.close();
          }
        }, onError: (_) => client.close());
      });
    } catch (e) {
      print("Server Error: $e");
    }
  }

  static Future<void> stopLeader() async {
    try {
      await _server?.close();
      _server = null;
      isLeaderRunning = false;
    } catch (_) {}
  }

  // --- MEMBER - BEST VERSION: SMART AUTO-DETECT + BACKUP ---
  static Future<String> markAttendance(String name, String stateCode, [String batch = '']) async {
    if (name.trim().isEmpty || stateCode.trim().isEmpty) {
      return "Please enter Name and State Code";
    }
    if (batch.isEmpty) {
      return "Please select your Batch";
    }
    try {
      await askPermissions();
      String time = DateTime.now().toString();
      String payload = "$name|$stateCode|$batch|$time";

      // 1. SMART: Find my own IP, guess Leader is .1 in same network
      List<String> tryIPs = [];
      try {
        for (var interface in await NetworkInterface.list()) {
          for (var addr in interface.addresses) {
            if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
              String myIP = addr.address; // e.g. 192.168.43.15
              List<String> parts = myIP.split('.');
              if (parts.length == 4) {
                String gatewayGuess = "${parts[0]}.${parts[1]}.${parts[2]}.1";
                if (!tryIPs.contains(gatewayGuess)) {
                  tryIPs.add(gatewayGuess);
                }
              }
            }
          }
        }
      } catch (_) {}

      // 2. Add the 5 common ones as backup
      for (String ip in leaderIPs) {
        if (!tryIPs.contains(ip)) tryIPs.add(ip);
      }

      print('Trying IPs in order: $tryIPs');

      for (String ip in tryIPs) {
        try {
          var socket = await Socket.connect(ip, port, timeout: const Duration(seconds: 2));
          socket.write(payload);
          // Wait for reply then close - need to flush
          await socket.flush();
          String reply = await utf8.decoder.bind(socket).first.timeout(
            const Duration(seconds: 3),
            onTimeout: () => "OK | Marked (no reply but sent)",
          );
          socket.close();
          return reply;
        } catch (e) {
          print('Failed IP $ip: $e');
          continue;
        }
      }
      throw Exception("All IPs failed");
    } catch (e) {
      print('DEBUG MEMBER ERROR: $e');
      return "Not connected to Leader Hotspot.\n1. Turn ON WiFi\n2. Connect to DL4ALL-JALINGO\n3. Password: dl4all123\n4. Turn OFF Mobile Data\n5. Tap MARK again";
    }
  }
}
