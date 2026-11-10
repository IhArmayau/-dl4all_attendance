import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'hotspot_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DL4AllApp());
}

// PROFESSIONAL ATTENDANCE STORE - With DATE + BATCH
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

// ---------------- HOME - PROFESSIONAL ----------------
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
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 8))],
                  ),
                  child: const Icon(Icons.school, size: 80, color: Colors.green),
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
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.verified_user, size: 22),
                    label: const Text("I AM LEADER", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, elevation: 3),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderScreen())),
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

// ---------------- LEADER ----------------
class LeaderScreen extends StatefulWidget {
  const LeaderScreen({super.key});
  @override
  State<LeaderScreen> createState() => _LeaderScreenState();
}

class _LeaderScreenState extends State<LeaderScreen> {
  String status = "Tap START to open Hotspot";

  @override
  void initState() {
    super.initState();
    HotspotService.onAttendanceReceived = (name, code, batch, time, date) {
      if (!mounted) return;
      setState(() {
        attendanceList.add(AttendanceRecord(name, code, batch, time, date));
      });
    };
  }

  String getTodayDate() {
    final now = DateTime.now();
    return "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
  }

  void start() async {
    setState(() => status = "Starting Hotspot DL4ALL-JALINGO...");
    String result = await HotspotService.startAsLeader();
    setState(() => status = result);
  }

  void copyList() {
    if (attendanceList.isEmpty) {
      setState(() => status = "No attendance yet");
      return;
    }
    String text = "DL4ALL JALINGO ATTENDANCE\nDate: ${getTodayDate()}\n© 2026 DL4ALL\n\n";
    for (int i = 0; i < attendanceList.length; i++) {
      text += "${i + 1}. ${attendanceList[i].name} | ${attendanceList[i].code} | Batch ${attendanceList[i].batch} | ${attendanceList[i].date} | ${attendanceList[i].time}\n";
    }
    text += "\nDeveloped by HABIBU ARMAYAU ISAH TR/26B/1651 - DL4ALL PROJECT MANAGER";
    text += "\nInitiated under IDAJILI JOHN OJOCHEGBE - CDS PRESIDENT";
    text += "\n© 2026 DL4ALL Jalingo";
    Clipboard.setData(ClipboardData(text: text));
    setState(() => status = "COPIED! Paste in WhatsApp to LGI");
  }

  void exportToExcel() {
    if (attendanceList.isEmpty) {
      setState(() => status = "No attendance yet to export");
      return;
    }
    String csv = "S/N,Full Name,State Code,Batch,Date,Time Marked\n";
    for (int i = 0; i < attendanceList.length; i++) {
      csv += "${i + 1},${attendanceList[i].name},${attendanceList[i].code},${attendanceList[i].batch},${attendanceList[i].date},${attendanceList[i].time}\n";
    }
    csv += "\n,,,,\nDL4ALL JALINGO CDS GROUP,,,\nDeveloped by HABIBU ARMAYAU ISAH,TR/26B/1651,DL4ALL PROJECT MANAGER,,\n";
    csv += "Initiated under IDAJILI JOHN OJOCHEGBE,CDS PRESIDENT,DL4ALL JALINGO,,\n";
    csv += "© 2026 DL4ALL Jalingo,,,,\n";
    Clipboard.setData(ClipboardData(text: csv));
    setState(() => status = "EXCEL COPIED! Open Excel > Paste > Save as .xlsx");
  }

  void clearList() {
    setState(() {
      attendanceList.clear();
      status = "List cleared for new CDS day";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("DL4ALL Leader - Live List"), backgroundColor: Colors.green, foregroundColor: Colors.white, centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade100)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Hotspot Name: DL4ALL-JALINGO", style: TextStyle(fontWeight: FontWeight.bold)),
                  const Text("Password: dl4all123"),
                  const SizedBox(height: 6),
                  Text(status, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: start, style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), child: const Text("START ATTENDANCE"))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: copyList, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), child: const Text("COPY LIST"))),
                const SizedBox(width: 8),
                IconButton(onPressed: clearList, icon: const Icon(Icons.delete, color: Colors.red), tooltip: "Clear List"),
              ],
            ),
            const SizedBox(height: 8),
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
              child: attendanceList.isEmpty
                  ? const Center(child: Text("No one has marked yet.\nWaiting...", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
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
                    ),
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

  final List<String> batches = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

  String _userFriendlyError(String raw) {
    print('DEBUG ERROR: $raw');
    if (raw.toLowerCase().contains('socket') ||
        raw.toLowerCase().contains('network') ||
        raw.toLowerCase().contains('unreachable') ||
        raw.toLowerCase().contains('connection') ||
        raw.toLowerCase().contains('failed') ||
        raw.toLowerCase().contains('error')) {
      return 'Not connected to Leader Hotspot.\n\n1. Turn ON WiFi\n2. Connect to DL4ALL-JALINGO\n3. Password: dl4all123\n4. Tap MARK again';
    }
    return raw;
  }

  void mark() async {
    if (nameController.text.trim().isEmpty) {
      setState(() { status = "Please enter your Full Name"; isError = true; });
      return;
    }
    if (codeController.text.trim().isEmpty) {
      setState(() { status = "Please enter your State Code\ne.g. TR/26B/1651"; isError = true; });
      return;
    }
    if (selectedBatch == null) {
      setState(() { status = "Please select your Batch"; isError = true; });
      return;
    }

    setState(() { status = "Connecting to DL4ALL-JALINGO..."; isError = false; });

    try {
      String result = await HotspotService.markAttendance(
        nameController.text.trim(),
        codeController.text.trim(),
        selectedBatch!,
      );

      if (result.toLowerCase().contains('not connected') ||
          result.toLowerCase().contains('unreachable') ||
          result.toLowerCase().contains('failed')) {
        setState(() { status = _userFriendlyError(result); isError = true; });
        return;
      }

      final now = DateTime.now();
      String nowTime = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
      String todayDate = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";

      // For single-phone testing: also add locally. Leader will also add via socket when using 2 phones.
      final exists = attendanceList.any((e) => e.code == codeController.text.trim().toUpperCase());
      if (!exists) {
        attendanceList.add(AttendanceRecord(
          nameController.text.trim().toUpperCase(),
          codeController.text.trim().toUpperCase(),
          selectedBatch!,
          nowTime,
          todayDate,
        ));
      }

      setState(() {
        status = "Attendance Marked!\n${nameController.text.trim()} - Batch $selectedBatch\nAdded on $todayDate at $nowTime";
        isError = false;
      });
    } catch (e) {
      setState(() { status = _userFriendlyError(e.toString()); isError = true; });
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
            const SizedBox(height: 20),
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
              child: ElevatedButton(onPressed: mark, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white), child: const Text("MARK MY ATTENDANCE", style: TextStyle(fontWeight: FontWeight.bold))),
            ),
            const SizedBox(height: 20),
            Text(status, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: isError ? Colors.red : Colors.green)),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 8),
            const Text("© 2026 DL4ALL - Jalingo | Taraba State", style: TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const Text("Digital Literacy For All • NYSC CDS Group", style: TextStyle(fontSize: 11, color: Colors.grey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
