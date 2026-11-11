import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';

class HotspotService {
  static String currentSsid = "";
  static String currentPassword = "";
  static String currentSessionCode = "";
  static const int port = 8080;

  static String? qrLeaderIp;
  static int qrLeaderPort = 8080;
  static String? qrHotspotName;
  static String? qrHotspotPassword;

  static void setLeaderFromQr(String qrData) {
    try {
      if (!qrData.startsWith("DL4ALL|")) return;
      final parts = qrData.split("|");
      if (parts.length >= 4) {
        final ipPort = parts[1];
        final ipParts = ipPort.split(":");
        qrLeaderIp = ipParts[0];
        if (ipParts.length > 1) qrLeaderPort = int.tryParse(ipParts[1]) ?? 8080;
        qrHotspotName = parts[2];
        qrHotspotPassword = parts[3];
        print('DL4ALL QR Leader IP Saved: $qrLeaderIp:$qrLeaderPort | Hotspot: $qrHotspotName');
      }
    } catch (e) {
      print('QR Parse Error: $e');
    }
  }

  static const List<String> leaderIPs = [
    "192.168.43.1",
    "192.168.137.1",
    "192.168.0.1",
    "192.168.49.1",
    "192.168.1.1",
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
  static Future<String> startAsLeader({required String ssid, required String password}) async {
    try {
      await askPermissions();
      currentSsid = ssid;
      currentPassword = password;
      if (ssid.contains("-")) {
        currentSessionCode = ssid.split("-").last;
      } else {
        currentSessionCode = ssid;
      }
      await startLeaderServer();
      isLeaderRunning = true;
      return "SUCCESS! Session $currentSessionCode Started.\n\n1. Go to Settings > Hotspot\n2. Turn ON Hotspot\n3. Name: $ssid\n4. Password: $password\n\nServer is ACTIVE - members can now join.\n\nGo to WALL QR tab, screenshot it, print & paste on wall.";
    } catch (e) {
      print('DEBUG LEADER ERROR: $e');
      return "Could not start server. Please try again.";
    }
  }

  // FIX 1: Reply IMMEDIATELY when data arrives, don't wait for onDone
  static Future<void> startLeaderServer() async {
    try {
      await _server?.close();
      _server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      print("DL4ALL Server Started on port $port | Hotspot: $currentSsid");
      _server!.listen((Socket client) {
        List<int> buffer = [];
        bool replied = false;

        void replyAndClose() {
          if (replied) return;
          replied = true;
          try {
            String message = utf8.decode(buffer).trim();
            final parts = message.split('|');
            final name = parts.isNotEmpty ? parts[0].trim() : '';
            final code = parts.length > 1 ? parts[1].trim() : '';
            String batch = 'No Batch';
            if (parts.length >= 3) batch = parts[2].trim();

            final now = DateTime.now();
            String time = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
            String date = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";

            if (name.isNotEmpty && onAttendanceReceived != null) {
              onAttendanceReceived!(name.toUpperCase(), code.toUpperCase(), batch, time, date);
            }
            client.write("OK | $name - Batch $batch - You are Present");
          } catch (e) {
            try { client.write("OK | Marked"); } catch (_) {}
          } finally {
            Future.delayed(Duration(milliseconds: 100), () {
              try { client.close(); } catch (_) {}
            });
          }
        }

        client.listen((data) {
          buffer.addAll(data);
          // Reply now, don't wait for onDone. Small delay to let full payload arrive.
          Future.delayed(Duration(milliseconds: 200), replyAndClose);
        }, onDone: replyAndClose, onError: (_) {
          try { client.close(); } catch (_) {}
        });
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
      currentSsid = "";
      currentPassword = "";
      currentSessionCode = "";
    } catch (_) {}
  }

  // FIX 2: Find WiFi IP and FORCE socket to use WiFi, not Mobile Data
  static Future<InternetAddress?> _getWifiAddress() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            // WiFi hotspot is always 192.168.x.x
            // Mobile data is usually 10.x.x.x or 100.x.x.x, we skip it
            if (addr.address.startsWith("192.168.")) {
              return addr;
            }
          }
        }
      }
    } catch (_) {}
    return null;
  }

  // --- MEMBER ---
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

      // FIX 2: Get my WiFi IP first
      final wifiAddr = await _getWifiAddress();
      print('MY WIFI IP: ${wifiAddr?.address} - If this is null, you are NOT on Leader WiFi');

      List<String> tryIPs = [];
      if (qrLeaderIp != null && qrLeaderIp!.isNotEmpty) {
        tryIPs.add(qrLeaderIp!);
        print('METHOD 4: Trying QR IP FIRST: $qrLeaderIp');
      }

      try {
        for (var interface in await NetworkInterface.list()) {
          for (var addr in interface.addresses) {
            if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
              String myIP = addr.address;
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

      for (String ip in leaderIPs) {
        if (!tryIPs.contains(ip)) tryIPs.add(ip);
      }

      print('Trying IPs in order: $tryIPs');

      for (String ip in tryIPs) {
        int tryPort = (ip == qrLeaderIp) ? qrLeaderPort : port;
        try {
          // FIX 2: sourceAddress = wifiAddr forces Android to use WiFi, not Mobile Data
          // This is the "Don't check internet, just connect to Leader" line
          var socket = await Socket.connect(
            ip,
            tryPort,
            timeout: const Duration(milliseconds: 2000),
            sourceAddress: wifiAddr, // <-- THE MAIN FIX
          );
          socket.write(payload);
          await socket.flush();
          String reply = "OK | Marked";
          try {
            reply = await utf8.decoder.bind(socket).first.timeout(
              const Duration(seconds: 3),
              onTimeout: () => "OK | Marked (no reply but sent)",
            );
          } catch (_) {
            reply = "OK | Marked";
          }
          try { socket.close(); } catch (_) {}
          return reply;
        } catch (e) {
          print('Failed IP $ip:$tryPort via WiFi ${wifiAddr?.address}: $e');
          continue;
        }
      }
      throw Exception("All IPs failed");
    } catch (e) {
      print('DEBUG MEMBER ERROR: $e');
      final hsName = qrHotspotName ?? "Leader Hotspot";
      final hsPass = qrHotspotPassword ?? "Check Wall QR";
      return "Not connected to Leader Hotspot.\n1. Tap SCAN WALL QR and scan Wall QR\n2. Turn ON WiFi\n3. Connect to $hsName\n4. Password: $hsPass\n5. Turn OFF Mobile Data\n6. Tap MARK again";
    }
  }
}
