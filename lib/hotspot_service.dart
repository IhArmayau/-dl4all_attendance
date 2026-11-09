import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:permission_handler/permission_handler.dart';

class HotspotService {
  static const String hotspotName = "DL4ALL-JALINGO";
  static const String hotspotPassword = "dl4all123";
  static const String leaderIP = "192.168.43.1";
  static const int port = 8080;

  static ServerSocket? _server;
  static bool isLeaderRunning = false;

  // --- ASK PERMISSIONS FIRST ---
  static Future<bool> askPermissions() async {
    if (Platform.isAndroid) {
      await [
        Permission.location,
        Permission.nearbyWifiDevices,
        Permission.locationWhenInUse,
        Permission.changeWifiState,
        Permission.accessWifiState,
      ].request();
    }
    return true;
  }

  // --- LEADER: START HOTSPOT + SERVER ---
  static Future<String> startAsLeader() async {
    try {
      await askPermissions();

      // Safely attempt to turn on WiFi / Hotspot with error handling
      try {
        await WiFiForIoTPlugin.setEnabled(true, shouldOpenSettings: false);
      } catch (e) {
        print("WiFi enable warning: $e");
      }

      try {
        await WiFiForIoTPlugin.setWiFiAPEnabled(true);
        await WiFiForIoTPlugin.setWiFiAPSSID(hotspotName);
        await WiFiForIoTPlugin.setWiFiAPPreSharedKey(hotspotPassword);
      } catch (e) {
        print("Hotspot configuration warning (OS restricted): $e");
        // Even if automatic hotspot creation is blocked by modern Android OS, 
        // we can still run the server so devices on the same network can communicate.
      }

      // Start Server to listen for members
      await startLeaderServer();

      isLeaderRunning = true;
      return "SUCCESS: DL4ALL-Jalingo Leader Server Active";
    } catch (e) {
      return "ERROR: Cannot start leader mode. $e";
    }
  }

  static Future<void> startLeaderServer() async {
    try {
      // Close old server if any
      await _server?.close();

      _server = await ServerSocket.bind(InternetAddress.anyIPv4, port);
      print("DL4ALL Jalingo Server Started on port $port");

      _server!.listen((Socket client) {
        client.listen((data) {
          try {
            String message = utf8.decode(data);
            print("DL4ALL Received: $message");

            // Reply: You are Present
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

  // --- LEADER: STOP HOTSPOT ---
  static Future<void> stopLeader() async {
    try {
      await _server?.close();
      _server = null;
      isLeaderRunning = false;
      await WiFiForIoTPlugin.setWiFiAPEnabled(false);
    } catch (_) {}
  }

  // --- MEMBER: CONNECT + MARK ATTENDANCE ---
  static Future<String> markAttendance(String name, String stateCode) async {
    if (name.trim().isEmpty || stateCode.trim().isEmpty) {
      return "ERROR: Please enter Name and State Code";
    }

    try {
      await askPermissions();

      // Connect to Leader Hotspot
      bool connected = await WiFiForIoTPlugin.connect(
        hotspotName,
        password: hotspotPassword,
        joinOnce: true,
        security: NetworkSecurity.WPA,
      );

      if (!connected) {
        return "ERROR: Cannot connect. Are you near Leader? Turn ON WiFi.";
      }

      // Wait 2 seconds for WiFi to settle
      await Future.delayed(const Duration(seconds: 2));

      // Connect to Leader Server
      var socket = await Socket.connect(
        leaderIP,
        port,
        timeout: const Duration(seconds: 5),
      );

      // Send: Name | StateCode | Time
      String time = DateTime.now().toString();
      socket.write("$name|$stateCode|$time");

      // Wait for reply
      String reply = await utf8.decoder.bind(socket).first.timeout(
        const Duration(seconds: 5),
        onTimeout: () => "OK | Marked (no reply but sent)",
      );

      socket.close();
      return reply;
    } catch (e) {
      return "ERROR: You are not at DL4ALL Jalingo venue. Make sure Leader started hotspot. ($e)";
    }
  }
}