import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:gal/gal.dart';
import 'package:wifi_iot/wifi_iot.dart';
import 'package:image_picker/image_picker.dart';
import 'hotspot_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DL4AllApp());
}

const String developerPhone = '08065395103';
const String leaderUsername = "DL4ALL";
// PRESIDENT ONLY - DO NOT SHARE WITH MEMBERS
const String leaderPassword = "JALINGO2026";
const String appLogo = 'assets/icon/dl4all_logo.jpeg';

class AttendanceRecord {
  final String name;
  final String code;
  final String batch;
  final String time;
  final String date;
  AttendanceRecord(this.name, this.code, this.batch, this.time, this.date);
}

List<AttendanceRecord> attendanceList = [];

class DL4AllApp extends StatelessWidget {
  const DL4AllApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DL4ALL Attendance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// ---------------- HOME ----------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 150,
                  height: 150,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8))],
                    border: Border.all(color: Colors.green.shade100, width: 3),
                  ),
                  child: ClipOval(
                    child: Image.asset(appLogo, width: 130, height: 130, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 16),
                const Text("DL4ALL", style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Colors.green, letterSpacing: 1)),
                const Text("Digital Literacy For All", style: TextStyle(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                  child: const Text("JALINGO CDS GROUP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                ),
                const SizedBox(height: 8),
                const Text("Mark Attendance in Seconds • No Internet Needed", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.verified_user, size: 22),
                    label: const Text("I AM LEADER", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, elevation: 3),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderLoginScreen())),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.person, size: 22),
                    label: const Text("I AM MEMBER", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.blue, side: const BorderSide(color: Colors.blue, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemberScreen())),
                  ),
                ),
                const SizedBox(height: 32),
                const Text("Developed by", style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 2),
                const Text("HABIBU ARMAYAU ISAH", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.3)),
                const SizedBox(height: 2),
                const Text("TR/26B/1651  |  DL4ALL PROJECT MANAGER", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: developerPhone));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Developer number copied: $developerPhone'), duration: Duration(seconds: 2)));
                  },
                  child: const Text("Developer Contact: $developerPhone  •  Tap to copy", style: TextStyle(color: Colors.grey, fontSize: 11)),
                ),
                const SizedBox(height: 10),
                const Text("Initiated under the Leadership of", style: TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 2),
                const Text("IDAJILI JOHN OJOCHEGBE", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
                const Text("CDS President, DL4ALL Jalingo", style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w600)),
                const SizedBox(height: 18),
                const Divider(),
                const SizedBox(height: 10),
                const Text("© 2026 DL4ALL - Jalingo | Taraba State", style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                const SizedBox(height: 3),
                const Text("Digital Literacy For All • NYSC CDS Group", style: TextStyle(color: Colors.grey, fontSize: 11), textAlign: TextAlign.center),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- LEADER LOGIN ----------------
class LeaderLoginScreen extends StatefulWidget {
  const LeaderLoginScreen({super.key});
  @override
  State<LeaderLoginScreen> createState() => _LeaderLoginScreenState();
}

class _LeaderLoginScreenState extends State<LeaderLoginScreen> {
  final userController = TextEditingController();
  final passController = TextEditingController();
  String status = "";
  bool isLoading = false;
  bool showPassword = false;

  void login() async {
    if (userController.text.trim().isEmpty || passController.text.trim().isEmpty) {
      setState(() => status = "❌ Enter Username and Password");
      return;
    }
    setState(() { isLoading = true; status = ""; });
    await Future.delayed(const Duration(milliseconds: 400));
    if (userController.text.trim().toUpperCase() == leaderUsername &&
        passController.text.trim() == leaderPassword) {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LeaderScreen()));
    } else {
      setState(() {
        isLoading = false;
        status = "❌ Wrong Username or Password\nOnly DL4ALL Leaders can enter.";
      });
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) setState(() => status = "");
      });
    }
  }

  @override
  void dispose() {
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Leader Login"), backgroundColor: Colors.green, foregroundColor: Colors.white, centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 120,
              height: 120,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.green.shade100, width: 3),
                boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.12), blurRadius: 15, offset: const Offset(0, 6))],
              ),
              child: ClipOval(child: Image.asset(appLogo, width: 104, height: 104, fit: BoxFit.contain)),
            ),
            const SizedBox(height: 16),
            const Text("LEADER ONLY", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.green)),
            const Text("DL4ALL Jalingo - Authorized Access", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            TextField(
              controller: userController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: "Username", hintText: "DL4ALL", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: passController,
              obscureText: !showPassword,
              decoration: InputDecoration(
                labelText: "Password",
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(showPassword ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => showPassword = !showPassword),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 54,
              child: ElevatedButton(
                onPressed: isLoading ? null : login,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("LOGIN AS LEADER", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 16),
            if (status.isNotEmpty) Text(status, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            const Text("PRESIDENT ONLY - Do not share this login with members.", textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF1B5E20), fontSize: 13, fontWeight: FontWeight.bold)),
            const Text("Forgot password? Contact Developer: $developerPhone", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 8),
            const Text("HABIBU ARMAYAU ISAH | TR/26B/1651\nPresident: IDAJILI JOHN OJOCHEGBE", textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// ---------------- LEADER ----------------
class LeaderScreen extends StatefulWidget {
  const LeaderScreen({super.key});
  @override
  State<LeaderScreen> createState() => _LeaderScreenState();
}

class _LeaderScreenState extends State<LeaderScreen> {
  String status = "Tap START to open Attendance";
  int tabIndex = 0;
  String sessionCode = "";
  String sessionSsid = "";
  String sessionPassword = "";
  String wallQrData = "";
  bool _backupScanLocked = false;
  String _lastScannedCode = "";
  final GlobalKey _wallQrKey = GlobalKey();
  bool isSavingWallQr = false;
  Timer? _statusTimer;
  String savedSessionCode = "";
  bool hasSavedSession = false;

  void showMsg(String msg, bool isError) {
    _statusTimer?.cancel();
    setState(() => status = msg);
    _statusTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        if (sessionCode.isNotEmpty) {
          status = "✅ Session $sessionCode is LIVE";
        } else {
          status = "Tap START to open Attendance";
        }
      });
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadSavedSession();
    HotspotService.onAttendanceReceived = (name, code, batch, time, date) {
      if (!mounted) return;
      final exists = attendanceList.any((e) => e.code == code.toUpperCase());
      if (exists) {
        showMsg("❌ $code already marked!", true);
        return;
      }
      setState(() {
        attendanceList.add(AttendanceRecord(name, code, batch, time, date));
      });
      showMsg("✅ $name marked!", false);
    };
  }

  String getTodayDate() {
    final now = DateTime.now();
    return "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
  }

  Future<void> _saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('dl4all_session_date', getTodayDate());
    await prefs.setString('dl4all_session_code', sessionCode);
    await prefs.setString('dl4all_session_ssid', sessionSsid);
    await prefs.setString('dl4all_session_pass', sessionPassword);
  }

  Future<void> _clearSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('dl4all_session_date');
    await prefs.remove('dl4all_session_code');
    await prefs.remove('dl4all_session_ssid');
    await prefs.remove('dl4all_session_pass');
  }

  Future<void> _loadSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedDate = prefs.getString('dl4all_session_date');
    final String? savedCode = prefs.getString('dl4all_session_code');
    final String? savedSsid = prefs.getString('dl4all_session_ssid');
    final String? savedPass = prefs.getString('dl4all_session_pass');
    if (savedDate == getTodayDate() && savedCode != null && savedCode.isNotEmpty && savedSsid != null && savedPass != null) {
      if (!mounted) return;
      setState(() {
        savedSessionCode = savedCode;
        hasSavedSession = true;
        status = "✅ Found today's session $savedCode - Tap RESUME to continue with same QR";
      });
    } else {
      if (savedDate != null && savedDate != getTodayDate()) {
        await _clearSavedSession();
      }
    }
  }

  Future<String> _detectLeaderIp() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback && addr.address.startsWith("192.168.")) {
            final parts = addr.address.split('.');
            if (parts.length == 4) return "${parts[0]}.${parts[1]}.${parts[2]}.1";
          }
        }
      }
    } catch (_) {}
    return "192.168.43.1";
  }

  void _generateSession() {
    final rnd = Random();
    final code = (1000 + rnd.nextInt(9000)).toString();
    final pass = (10000000 + rnd.nextInt(90000000)).toString();
    sessionCode = code;
    sessionSsid = "DL4ALL-$code";
    sessionPassword = pass;
  }

  void start() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedDate = prefs.getString('dl4all_session_date');
    final String? savedCode = prefs.getString('dl4all_session_code');
    final String? savedSsid = prefs.getString('dl4all_session_ssid');
    final String? savedPass = prefs.getString('dl4all_session_pass');
    if (savedDate == getTodayDate() && savedCode != null && savedCode.isNotEmpty && savedSsid != null && savedPass != null) {
      sessionCode = savedCode;
      sessionSsid = savedSsid;
      sessionPassword = savedPass;
      setState(() => status = "Resuming Session $sessionCode...");
    } else {
      _generateSession();
      await _saveSession();
      setState(() => status = "Starting Session $sessionCode...");
    }
    String result = await HotspotService.startAsLeader(ssid: sessionSsid, password: sessionPassword);
    final realIp = await _detectLeaderIp();
    await _saveSession();
    setState(() {
      wallQrData = "DL4ALL|$realIp:8080|$sessionSsid|$sessionPassword";
      status = sessionCode.isEmpty ? result : "✅ Session $sessionCode is LIVE - Same QR All Day";
      hasSavedSession = true;
      savedSessionCode = sessionCode;
      tabIndex = 1;
    });
    _statusTimer?.cancel();
    _statusTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => status = "✅ Session $sessionCode is LIVE - Same QR All Day");
    });
  }

  void startNewSession() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Start New Session?"),
        content: Text("This will KILL the old QR $sessionCode.\nOld printed paper will STOP working.\n\nAre you sure you want a NEW QR?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("CANCEL")),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), child: const Text("YES, NEW QR")),
        ],
      ),
    );
    if (confirm != true) return;
    await _clearSavedSession();
    _generateSession();
    setState(() => status = "Starting NEW Session $sessionCode...");
    String result = await HotspotService.startAsLeader(ssid: sessionSsid, password: sessionPassword);
    final realIp = await _detectLeaderIp();
    await _saveSession();
    setState(() {
      wallQrData = "DL4ALL|$realIp:8080|$sessionSsid|$sessionPassword";
      status = "✅ NEW Session $sessionCode is LIVE";
      hasSavedSession = true;
      savedSessionCode = sessionCode;
      tabIndex = 1;
    });
  }

  void onBackupScan(BarcodeCapture capture) {
    if (_backupScanLocked) return;
    final String? code = capture.barcodes.first.rawValue;
    if (code == null || !code.startsWith("DL4ALL-MEMBER|")) return;
    if (code == _lastScannedCode) return;
    _backupScanLocked = true;
    _lastScannedCode = code;
    final parts = code.split("|");
    if (parts.length < 4) {
      _backupScanLocked = false;
      return;
    }
    final name = parts[1];
    final memberCode = parts[2].toUpperCase();
    final batch = parts[3];
    final now = DateTime.now();
    final time = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
    final date = getTodayDate();
    final exists = attendanceList.any((e) => e.code == memberCode);
    if (exists) {
      showMsg("❌ $memberCode already marked!", true);
    } else {
      setState(() {
        attendanceList.add(AttendanceRecord(name, memberCode, batch, time, date));
      });
      showMsg("✅ BEEP - $name marked via Card!", false);
    }
    Future.delayed(const Duration(seconds: 2), () {
      _backupScanLocked = false;
      _lastScannedCode = "";
    });
  }

  void copyList() {
    if (attendanceList.isEmpty) {
      showMsg("❌ No attendance yet", true);
      return;
    }
    String text = "DL4ALL JALINGO ATTENDANCE - ${getTodayDate()}\n\n";
    for (int i = 0; i < attendanceList.length; i++) {
      text += "${i + 1}. ${attendanceList[i].name} | ${attendanceList[i].code} | Batch ${attendanceList[i].batch} | ${attendanceList[i].date} | ${attendanceList[i].time}\n";
    }
    Clipboard.setData(ClipboardData(text: text));
    showMsg("✅ COPIED!", false);
  }

  void exportToExcel() async {
    if (attendanceList.isEmpty) {
      showMsg("❌ No attendance yet to export", true);
      return;
    }
    String csv = "S/N,Full Name,State Code,Batch,Date,Time Marked\n";
    for (int i = 0; i < attendanceList.length; i++) {
      csv += "${i + 1},\"${attendanceList[i].name}\",${attendanceList[i].code},${attendanceList[i].batch},${attendanceList[i].date},${attendanceList[i].time}\n";
    }
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/DL4ALL_Attendance_${getTodayDate().replaceAll('/', '-')}.csv');
      await file.writeAsString(csv);
      await Share.shareXFiles([XFile(file.path)], text: 'DL4ALL Jalingo Attendance - ${getTodayDate()}', subject: 'DL4ALL Attendance');
      showMsg("✅ EXCEL READY!", false);
    } catch (e) {
      Clipboard.setData(ClipboardData(text: csv));
      showMsg("⚠️ Sharing failed, COPIED instead.", true);
    }
  }

  void clearList() {
    setState(() {
      attendanceList.clear();
    });
    showMsg("List cleared", false);
  }

  Future<void> _saveWallQrToGallery() async {
    if (wallQrData.isEmpty) return;
    setState(() { isSavingWallQr = true; });
    try {
      final RenderRepaintBoundary boundary = _wallQrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      var image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw "Could not capture";
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/DL4ALL_WALL_QR_$sessionCode.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      if (await Gal.hasAccess()) {
        await Gal.putImage(file.path);
      } else {
        bool granted = await Gal.requestAccess();
        if (!granted) {
          setState(() { isSavingWallQr = false; });
          showMsg("❌ Allow Gallery permission", true);
          return;
        }
        await Gal.putImage(file.path);
      }
      setState(() { isSavingWallQr = false; });
      showMsg("✅ Wall QR Saved to Gallery!", false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Wall QR Saved to Gallery'), backgroundColor: Colors.green, duration: Duration(seconds: 2)),
      );
    } catch (e) {
      setState(() { isSavingWallQr = false; });
      showMsg("❌ Save failed", true);
    }
  }

  Future<void> _shareWallQr() async {
    try {
      final RenderRepaintBoundary boundary = _wallQrKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      var image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/DL4ALL_WALL_QR_$sessionCode.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await Share.shareXFiles([XFile(file.path)], text: 'DL4ALL Jalingo - WALL QR - Meeting Code $sessionCode');
    } catch (e) {
      showMsg("❌ Share failed", true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (tabIndex == 1) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("DL4ALL - WALL QR"),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => tabIndex = 0),
          ),
        ),
        body: _buildWallQr(),
      );
    }
    // ONLY CHANGE: BACKUP SCAN - FULL SCREEN BIG CAMERA
    if (tabIndex == 2) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text("DL4ALL - BACKUP SCAN"),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => setState(() => tabIndex = 0),
          ),
          actions: [
            Center(child: Padding(padding: const EdgeInsets.only(right: 12), child: Text("Scanned: ${attendanceList.length}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)))),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: Colors.orange.shade50,
              child: Text(status.isEmpty ? "BACKUP MODE - Point camera to Member ID Card" : status, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: Row(
                children: [
                  Expanded(child: _tabButton(0, "LIVE LIST")),
                  const SizedBox(width: 6),
                  Expanded(child: _tabButton(1, "WALL QR")),
                  const SizedBox(width: 6),
                  Expanded(child: _tabButton(2, "BACKUP SCAN")),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      MobileScanner(onDetect: onBackupScan),
                      Center(
                        child: Container(
                          width: 280,
                          height: 280,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.green, width: 3),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      const Positioned(
                        bottom: 14,
                        left: 0,
                        right: 0,
                        child: Text("Put Member ID Card QR inside green box", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text("PRESENT: ${attendanceList.length} MEMBERS  |  DATE: ${getTodayDate()}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 12),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text("DL4ALL Leader - Live List"), backgroundColor: Colors.green, foregroundColor: Colors.white, centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.green.shade100)),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                    child: const Icon(Icons.qr_code, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(sessionCode.isEmpty ? (hasSavedSession ? "SAVED SESSION: $savedSessionCode" : "MEETING CODE: --") : "MEETING CODE: $sessionCode", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.green)),
                        const SizedBox(height: 2),
                        Text(status, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        if (sessionSsid.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          Text("HOTSPOT NAME: $sessionSsid", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.black)),
                          const SizedBox(height: 3),
                          Text("HOTSPOT PASSWORD: $sessionPassword", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.red)),
                          const SizedBox(height: 4),
                          const Text("Settings > Hotspot > Set this Name + Password > Turn ON", style: TextStyle(fontSize: 11, color: Colors.black54)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (hasSavedSession && sessionCode.isEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.shade300)),
                child: Column(
                  children: [
                    Text("📋 You have a saved session for today: $savedSessionCode", style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                    const SizedBox(height: 4),
                    const Text("Old printed paper will still work if you tap RESUME.", textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _tabButton(0, "LIVE LIST")),
                const SizedBox(width: 6),
                Expanded(child: _tabButton(1, "WALL QR")),
                const SizedBox(width: 6),
                Expanded(child: _tabButton(2, "BACKUP SCAN")),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: start,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 6)),
                      child: FittedBox(child: Text(hasSavedSession && sessionCode.isEmpty ? "RESUME TODAY'S SESSION" : "START ATTENDANCE", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: copyList,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 6)),
                      child: const FittedBox(child: Text("COPY LIST", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 48, width: 48,
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(24)),
                  child: IconButton(onPressed: clearList, icon: const Icon(Icons.delete, color: Colors.red, size: 22), tooltip: "Clear List"),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (hasSavedSession) ...[
              SizedBox(
                width: double.infinity, height: 44,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text("START NEW SESSION - Kill Old QR", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                  onPressed: startNewSession,
                ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity, height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.table_chart),
                label: const Text("EXPORT TO EXCEL", style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade800, foregroundColor: Colors.white),
                onPressed: exportToExcel,
              ),
            ),
            const SizedBox(height: 12),
            Text("DATE: ${getTodayDate()}  |  PRESENT: ${attendanceList.length} MEMBERS", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.green)),
            const Divider(),
            Expanded(
              child: _buildLiveList(),
            ),
            const SizedBox(height: 8),
            const Center(child: Text("Developed by HABIBU ARMAYAU ISAH | TR/26B/1651\nPresident: IDAJILI JOHN OJOCHEGBE | DL4ALL Jalingo", textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey))),
            const SizedBox(height: 4),
            const Center(child: Text("© 2026 DL4ALL - Jalingo | Taraba State", textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(int index, String label) {
    final bool active = tabIndex == index;
    return SizedBox(
      height: 40,
      child: ElevatedButton(
        onPressed: () => setState(() => tabIndex = index),
        style: ElevatedButton.styleFrom(backgroundColor: active ? Colors.green : Colors.grey.shade200, foregroundColor: active ? Colors.white : Colors.black87, padding: const EdgeInsets.symmetric(horizontal: 4)),
        child: FittedBox(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
      ),
    );
  }

  Widget _buildLiveList() {
    if (attendanceList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.groups_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text("No one has marked yet.", style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.bold)),
            const Text("Waiting...", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      itemCount: attendanceList.length,
      itemBuilder: (context, i) {
        final r = attendanceList[i];
        return Card(
          elevation: 1,
          child: ListTile(
            leading: CircleAvatar(backgroundColor: Colors.green, foregroundColor: Colors.white, child: Text(r.batch, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
            title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${r.code} - Batch ${r.batch}\n${r.date}"),
            trailing: Text(r.time, style: const TextStyle(fontWeight: FontWeight.bold)),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _buildWallQr() {
    if (wallQrData.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.qr_code_2, size: 80, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              const Text("No QR Yet", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text("Tap BACK then START ATTENDANCE\nto generate Wall QR", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => setState(() => tabIndex = 0),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                child: const Text("GO BACK"),
              ),
            ],
          ),
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(
        children: [
          RepaintBoundary(
            key: _wallQrKey,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: ClipOval(child: Image.asset(appLogo, width: 66, height: 66, fit: BoxFit.contain)),
                  ),
                  const SizedBox(height: 8),
                  const Text("DL4ALL - JALINGO", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.green, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                    child: Text("MEETING CODE: $sessionCode", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white)),
                  ),
                  const SizedBox(height: 10),
                  const Text("SCAN TO MARK ATTENDANCE", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.black54, letterSpacing: 1)),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final double qrSize = constraints.maxWidth * 0.82;
                      return SizedBox(
                        width: qrSize,
                        height: qrSize,
                        child: QrImageView(data: wallQrData, size: qrSize),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi, color: Colors.green.shade700, size: 18),
                      const SizedBox(width: 6),
                      Text("Auto-Connect • No Password Needed", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text("© 2026 DL4ALL Jalingo | HABIBU ARMAYAU ISAH", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text("PRESENT: ${attendanceList.length} MEMBERS (Live - Not on printed paper)", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity, height: 54,
            child: ElevatedButton.icon(
              icon: isSavingWallQr ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.photo_library),
              label: Text(isSavingWallQr ? "SAVING..." : "SAVE WALL QR TO GALLERY", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
              onPressed: isSavingWallQr ? null : _saveWallQrToGallery,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity, height: 50,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.share),
              label: const Text("SHARE TO WHATSAPP / PRINT SHOP", style: TextStyle(fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.blue, side: const BorderSide(color: Colors.blue)),
              onPressed: _shareWallQr,
            ),
          ),
          const SizedBox(height: 16),
          const Text("PRINT AND PASTE ON WALL", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
          const SizedBox(height: 4),
          const Text("Tap SAVE, go to Gallery\nPrint on A4 paper, paste on wall", textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 13)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, height: 50,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.arrow_back),
              label: const Text("BACK TO LIVE LIST", style: TextStyle(fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.green, side: const BorderSide(color: Colors.green)),
              onPressed: () => setState(() => tabIndex = 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackupScan() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.orange.shade200)),
          child: const Text("BACKUP MODE - If Hotspot fails\nPoint camera to Member's Printed ID Card\nWorks with NO hotspot, NO internet", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        const SizedBox(height: 10),
        Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: MobileScanner(onDetect: onBackupScan))),
        const SizedBox(height: 8),
        Text("Scanned: ${attendanceList.length} members", style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ---------------- MEMBER ----------------
class MemberScreen extends StatefulWidget {
  const MemberScreen({super.key});
  @override
  State<MemberScreen> createState() => _MemberScreenState();
}

class _MemberScreenState extends State<MemberScreen> {
  final nameController = TextEditingController();
  final codeController = TextEditingController();
  String? selectedBatch;
  String status = "";
  bool isError = false;
  bool showScanner = false;
  String scannedLeaderInfo = "";
  bool _wallScanLocked = false;
  Timer? _msgTimer;

  final List<String> batches = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  void showMsg(String msg, bool error) {
    _msgTimer?.cancel();
    setState(() { status = msg; isError = error; });
    _msgTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() { status = ""; isError = false; });
    });
  }

  @override
  void dispose() {
    _msgTimer?.cancel();
    nameController.dispose();
    codeController.dispose();
    super.dispose();
  }

  String _userFriendlyError(String raw) {
    if (raw.toLowerCase().contains('socket') ||
        raw.toLowerCase().contains('network') ||
        raw.toLowerCase().contains('unreachable') ||
        raw.toLowerCase().contains('connection') ||
        raw.toLowerCase().contains('failed') ||
        raw.toLowerCase().contains('error')) {
      return 'Not connected to Leader Hotspot.\n\n1. Tap SCAN WALL QR\n2. Tap MARK again';
    }
    return raw;
  }

  String _todayKey() {
    final now = DateTime.now();
    return "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
  }

  Future<void> _processWallQrCode(String code) async {
    if (!code.startsWith("DL4ALL|")) {
      showMsg("❌ This is not a DL4ALL Wall QR", true);
      return;
    }
    setState(() { status = "Connecting to Leader Hotspot..."; isError = false; showScanner = false; });
    try {
      final parts = code.split("|");
      final String ssid = parts.length > 2 ? parts[2] : "";
      final String password = parts.length > 3 ? parts[3] : "";
      await WiFiForIoTPlugin.setEnabled(true);
      await Future.delayed(const Duration(seconds: 1));
      if (ssid.isNotEmpty) {
        await WiFiForIoTPlugin.connect(ssid, password: password, security: NetworkSecurity.WPA, joinOnce: true);
        await Future.delayed(const Duration(seconds: 2));
      }
      HotspotService.setLeaderFromQr(code);
      setState(() { scannedLeaderInfo = code; });
      showMsg("✅ Connected to Leader Hotspot! Ready to mark.", false);
    } catch (e) {
      HotspotService.setLeaderFromQr(code);
      setState(() { scannedLeaderInfo = code; });
      showMsg("✅ QR Scanned! If not connected, connect to Leader WiFi manually.", false);
    }
  }

  void onWallQrScan(BarcodeCapture capture) async {
    if (_wallScanLocked) return;
    final String? code = capture.barcodes.first.rawValue;
    if (code == null) return;
    _wallScanLocked = true;
    await _processWallQrCode(code);
    Future.delayed(const Duration(seconds: 2), () => _wallScanLocked = false);
  }

  Future<void> _uploadQrFromGallery() async {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      setState(() { status = "Reading QR from Gallery..."; isError = false; });
      final controller = MobileScannerController();
      final BarcodeCapture? result = await controller.analyzeImage(picked.path);
      await controller.dispose();
      if (result == null || result.barcodes.isEmpty) {
        showMsg("❌ No QR found in that image. Pick the Wall QR image from WhatsApp.", true);
        return;
      }
      final String? code = result.barcodes.first.rawValue;
      if (code == null || !code.startsWith("DL4ALL|")) {
        showMsg("❌ This is not a DL4ALL Wall QR. Pick the correct image.", true);
        return;
      }
      await _processWallQrCode(code);
    } catch (e) {
      showMsg("❌ Could not read QR. Try camera scan instead.", true);
    }
  }

  void mark() async {
    if (nameController.text.trim().isEmpty) {
      showMsg("❌ Please enter your Full Name", true);
      return;
    }
    if (codeController.text.trim().isEmpty) {
      showMsg("❌ Please enter your State Code e.g. TR/26B/1651", true);
      return;
    }
    if (selectedBatch == null) {
      showMsg("❌ Please select your Batch", true);
      return;
    }
    final String today = _todayKey();
    final String myCode = codeController.text.trim().toUpperCase();
    final prefs = await SharedPreferences.getInstance();
    final String? alreadyMarkedDate = prefs.getString('marked_date');
    final String? alreadyMarkedCode = prefs.getString('marked_code');
    if (alreadyMarkedDate == today) {
      showMsg("❌ BLOCKED! This phone already marked today for $alreadyMarkedCode.\nOne phone = One person.", true);
      return;
    }
    final codeExists = attendanceList.any((e) => e.code == myCode);
    if (codeExists) {
      showMsg("❌ BLOCKED! $myCode already marked today.", true);
      return;
    }
    setState(() { status = "Connecting to Leader..."; isError = false; });
    try {
      String result = await HotspotService.markAttendance(
        nameController.text.trim(),
        codeController.text.trim(),
        selectedBatch!,
      );
      if (result.toLowerCase().contains('not connected') ||
          result.toLowerCase().contains('unreachable') ||
          result.toLowerCase().contains('failed')) {
        showMsg(_userFriendlyError(result), true);
        return;
      }
      final now = DateTime.now();
      String nowTime = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
      String todayDate = _todayKey();
      final exists = attendanceList.any((e) => e.code == myCode);
      if (exists) {
        showMsg("❌ BLOCKED! $myCode already marked today.", true);
        return;
      }
      attendanceList.add(AttendanceRecord(
        nameController.text.trim().toUpperCase(),
        myCode,
        selectedBatch!,
        nowTime,
        todayDate,
      ));
      await prefs.setString('marked_date', today);
      await prefs.setString('marked_code', myCode);
      await prefs.setString('marked_name', nameController.text.trim().toUpperCase());
      showMsg("✅ Attendance Marked! ${nameController.text.trim()} - Batch $selectedBatch", false);
    } catch (e) {
      showMsg(_userFriendlyError(e.toString()), true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("DL4ALL Member"), backgroundColor: Colors.blue, foregroundColor: Colors.white, centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Welcome to DL4ALL Jalingo", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text("Mark your attendance in seconds", style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.orange.shade200)),
              child: const Text("⚠️ One Phone = One Person\nThis phone can mark only ONE attendance per day.", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(scannedLeaderInfo.isEmpty ? "1. SCAN WALL QR" : "✅ WALL QR SCANNED - READY TO MARK", style: const TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(backgroundColor: scannedLeaderInfo.isEmpty ? Colors.green : Colors.green.shade800, foregroundColor: Colors.white),
                onPressed: () => setState(() => showScanner = !showScanner),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity, height: 50,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.photo_library),
                label: const Text("UPLOAD QR FROM WHATSAPP / GALLERY", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.green, side: const BorderSide(color: Colors.green)),
                onPressed: _uploadQrFromGallery,
              ),
            ),
            const SizedBox(height: 6),
            const Text("Leader sent QR to WhatsApp? Download it, then tap UPLOAD above.", textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey)),
            if (showScanner) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 280,
                child: ClipRRect(borderRadius: BorderRadius.circular(12), child: MobileScanner(onDetect: onWallQrScan)),
              ),
              const SizedBox(height: 8),
              const Text("Point camera to Wall QR - WiFi will connect automatically", textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
            const SizedBox(height: 16),
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 14),
            TextField(controller: codeController, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(labelText: "State Code e.g TR/25A/1234", border: OutlineInputBorder(), prefixIcon: Icon(Icons.badge))),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: selectedBatch,
              decoration: const InputDecoration(labelText: "Select Batch", border: OutlineInputBorder(), prefixIcon: Icon(Icons.group)),
              items: batches.map((b) => DropdownMenuItem(value: b, child: Text('Batch $b'))).toList(),
              onChanged: (v) => setState(() => selectedBatch = v),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton(onPressed: mark, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), child: const Text("2. MARK MY ATTENDANCE", style: TextStyle(fontWeight: FontWeight.bold))),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 50,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.badge_outlined),
                label: const Text("MY ID CARD - For Printing / Backup", style: TextStyle(fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.green, side: const BorderSide(color: Colors.green)),
                onPressed: () {
                  if (nameController.text.trim().isEmpty || codeController.text.trim().isEmpty || selectedBatch == null) {
                    showMsg("❌ Enter Name + State Code + Batch first to generate ID Card", true);
                    return;
                  }
                  Navigator.push(context, MaterialPageRoute(builder: (_) => MemberIdCard(name: nameController.text.trim().toUpperCase(), stateCode: codeController.text.trim().toUpperCase(), batch: selectedBatch!)));
                },
              ),
            ),
            const SizedBox(height: 20),
            if (status.isNotEmpty)
              Text(status, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: isError ? Colors.red : Colors.green)),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 8),
            const Text("© 2026 DL4ALL - Jalingo | Taraba State", style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const Text("Digital Literacy For All • NYSC CDS Group", style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            const Text("Developer: HABIBU ARMAYAU ISAH • $developerPhone", style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ---------------- MEMBER ID CARD ----------------
class MemberIdCard extends StatefulWidget {
  final String name;
  final String stateCode;
  final String batch;
  const MemberIdCard({super.key, required this.name, required this.stateCode, required this.batch});
  @override
  State<MemberIdCard> createState() => _MemberIdCardState();
}

class _MemberIdCardState extends State<MemberIdCard> {
  final GlobalKey _cardKey = GlobalKey();
  String status = "";
  bool isSaving = false;
  Timer? _timer;

  void _showTemp(String msg) {
    _timer?.cancel();
    setState(() => status = msg);
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => status = "");
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<File?> _captureCard() async {
    try {
      final RenderRepaintBoundary boundary = _cardKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      var image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/DL4ALL_ID_${widget.stateCode.replaceAll('/', '_')}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      return file;
    } catch (e) {
      _showTemp("❌ Could not capture card");
      return null;
    }
  }

  void _saveDirectToGallery() async {
    setState(() { isSaving = true; status = "Saving to Gallery..."; });
    try {
      final file = await _captureCard();
      if (file == null) {
        setState(() { isSaving = false; status = "❌ Failed to save"; });
        return;
      }
      if (await Gal.hasAccess()) {
        await Gal.putImage(file.path);
      } else {
        bool granted = await Gal.requestAccess();
        if (!granted) {
          setState(() { isSaving = false; });
          _showTemp("❌ Please allow Gallery permission");
          return;
        }
        await Gal.putImage(file.path);
      }
      setState(() { isSaving = false; });
      _showTemp("✅ SAVED! Go to Gallery");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ ID Card Saved to Gallery'), backgroundColor: Colors.green, duration: Duration(seconds: 2)),
      );
    } catch (e) {
      setState(() { isSaving = false; });
      _showTemp("❌ Save failed");
    }
  }

  void _shareCard() async {
    final file = await _captureCard();
    if (file == null) return;
    await Share.shareXFiles([XFile(file.path)], text: 'My DL4ALL ID Card - ${widget.name} | ${widget.stateCode} | Batch ${widget.batch}');
    _showTemp("✅ Shared! Send to Print Shop");
  }

  @override
  Widget build(BuildContext context) {
    final String cardData = "DL4ALL-MEMBER|${widget.name}|${widget.stateCode}|${widget.batch}";
    return Scaffold(
      appBar: AppBar(title: const Text("My DL4ALL ID Card"), backgroundColor: Colors.green, foregroundColor: Colors.white, centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            RepaintBoundary(
              key: _cardKey,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.green.shade300, width: 2)),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: ClipOval(child: Image.asset(appLogo, width: 50, height: 50, fit: BoxFit.contain)),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("DL4ALL - JALINGO", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.green)),
                            Text("COMMUNITY DEVELOPMENT SERVICE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    QrImageView(data: cardData, size: 220),
                    const SizedBox(height: 12),
                    Text(widget.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                    Text(widget.stateCode, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                      child: Text("BATCH ${widget.batch}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                    const SizedBox(height: 10),
                    const Text("Bring this card to CDS - Leader can scan even if hotspot fails", textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 6),
                    const Text("© 2026 DL4ALL Jalingo | HABIBU ARMAYAU ISAH", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity, height: 54,
              child: ElevatedButton.icon(
                icon: isSaving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.photo_library),
                label: Text(isSaving ? "SAVING..." : "SAVE TO GALLERY", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                onPressed: isSaving ? null : _saveDirectToGallery,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text("SHARE TO WHATSAPP / PRINT SHOP", style: TextStyle(fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.blue, side: const BorderSide(color: Colors.blue)),
                onPressed: _shareCard,
              ),
            ),
            const SizedBox(height: 16),
            if (status.isNotEmpty)
              Text(status, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 6),
            const Text("Tap SAVE, go to Gallery\nTake it to print shop, print on card paper.", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}
