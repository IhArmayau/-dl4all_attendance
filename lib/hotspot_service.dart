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
      return "ERROR: $e";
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
            client.write("OK | You are Present in DL4ALL Jalingo | $message");
          } catch (_) {
            client.write("ERROR");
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
  static Future<String> markAttendance(String name, String stateCode) async {
    if (name.trim().isEmpty || stateCode.trim().isEmpty) {
      return "ERROR: Please enter Name and State Code";
    }
    try {
      await askPermissions();
      // Member must manually connect to WiFi first
      var socket = await Socket.connect(
        leaderIP, port,
        timeout: const Duration(seconds: 5),
      );
      String time = DateTime.now().toString();
      socket.write("$name|$stateCode|$time");
      String reply = await utf8.decoder.bind(socket).first.timeout(
        const Duration(seconds: 5),
        onTimeout: () => "OK | Marked (no reply but sent)",
      );
      socket.close();
      return reply;
    } catch (e) {
      return "ERROR: Not connected to Leader Hotspot.\n1. Turn ON WiFi\n2. Connect to DL4ALL-JALINGO\n3. Password: dl4all123\n4. Try again. ($e)";
    }
  }
}
