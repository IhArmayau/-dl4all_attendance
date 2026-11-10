import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:permission_handler/permission_handler.dart';

class HotspotService {
  static const String hotspotName = "DL4ALL-JALINGO";
  static const String hotspotPassword = "dl4all123";
  static const String leaderIP = "192.168.43.1";
  static const int port = 8080;

  static ServerSocket? _server;
  static bool isLeaderRunning = false;

  // NEW: Leader listens to this. When Member marks, Leader adds to list.
  static void Function(String name, String code, String batch, String time, String date)? onAttendanceReceived;

  static Future<bool> askPermissions() async {
    if (Platform.isAndroid) {
      await [
        Permission.location,
        Permission.locationWhenInUse,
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
      print('DEBUG LEADER ERROR: $e'); // only for you
      return "Could not start server. Please try again.";
    }
  }

  static Future<void> startLeaderServer() async {
    try {
      await _server?.close();
      _server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      print("DL4ALL Server Started on port $port");
      _server!.listen((Socket client) {
        client.listen((data) {
          try {
            String message = utf8.decode(data);
            // Expected: Name|StateCode|Batch|Time
            // Old format: Name|StateCode|Time - still supported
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

            // Send to Leader screen to add to list
            if (name.isNotEmpty && onAttendanceReceived != null) {
              onAttendanceReceived!(name.toUpperCase(), code.toUpperCase(), batch, time, date);
            }

            client.write("OK | $name - Batch $batch - You are Present");
          } catch (e) {
            print('DEBUG SERVER ERROR: $e');
            client.write("OK | Marked");
          }
        }, onDone: () => client.close());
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
      var socket = await Socket.connect(
        leaderIP, port,
        timeout: const Duration(seconds: 5),
      );
      String time = DateTime.now().toString();
      // NEW: Send Batch too - Name|Code|Batch|Time
      socket.write("$name|$stateCode|$batch|$time");
      String reply = await utf8.decoder.bind(socket).first.timeout(
        const Duration(seconds: 5),
        onTimeout: () => "OK | Marked (no reply but sent)",
      );
      socket.close();
      return reply;
    } catch (e) {
      // USER FRIENDLY ONLY - hide SocketException, errno, IP, port
      print('DEBUG MEMBER ERROR: $e'); // only you see this
      return "Not connected to Leader Hotspot.\n1. Turn ON WiFi\n2. Connect to DL4ALL-JALINGO\n3. Password: dl4all123\n4. Tap MARK again";
    }
  }
}
