import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'hotspot_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DL4AllApp());
}

// PROFESSIONAL ATTENDANCE STORE - With DATE
class AttendanceRecord {
  final String name;
  final String code;
  final String time;
  final String date;
  AttendanceRecord(this.name, this.code, this.time, this.date);
}

List<AttendanceRecord> attendanceList = [];

class DL4AllApp extends StatelessWidget {
  const DL4AllApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DL4ALL Attendance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                  child: const Icon(Icons.school, size: 80, color: Colors.green),
                ),
                const SizedBox(height: 16),
                const Text("DL4ALL", style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Colors.green)),
                const Text("Digital Literacy For All", style: TextStyle(fontSize: 16, color: Colors.black54)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)),
                  child: const Text("JALINGO CDS GROUP", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.admin_panel_settings),
                    label: const Text("I AM LEADER", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderScreen())),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity, height: 56,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.person),
                    label: const Text("I AM MEMBER", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.blue, side: const BorderSide(color: Colors.blue)),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemberScreen())),
                  ),
                ),
                const SizedBox(height: 40),
                const Text("Developed by", style: TextStyle(color: Colors.grey, fontSize: 12)),
                const Text("HABIBU ARMAYAU ISAH", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 16)),
                const Text("TR/26B/1651  |  DL4ALL PROJECT MANAGER", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 6),
                const Text("Initiated under the Leadership of", style: TextStyle(color: Colors.grey, fontSize: 11)),
                const Text("IDAJILI JOHN OJOCHEGBE", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
                const Text("CDS President, DL4ALL Jalingo", style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                const Text("DL4ALL - Jalingo | Taraba State", style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- LEADER - PROFESSIONAL LIVE LIST + EXCEL + DATE ----------------
class LeaderScreen extends StatefulWidget {
  const LeaderScreen({super.key});
  @override
  State<LeaderScreen> createState() => _LeaderScreenState();
}

class _LeaderScreenState extends State<LeaderScreen> {
  String status = "Tap START to open Hotspot";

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
    String text = "DL4ALL JALINGO ATTENDANCE\nDate: ${getTodayDate()}\n\n";
    for (int i = 0; i < attendanceList.length; i++) {
      text += "${i + 1}. ${attendanceList[i].name} | ${attendanceList[i].code} | ${attendanceList[i].date} | ${attendanceList[i].time}\n";
    }
    text += "\nDeveloped by HABIBU ARMAYAU ISAH TR/26B/1651 - DL4ALL PROJECT MANAGER";
    text += "\nInitiated under IDAJILI JOHN OJOCHEGBE - CDS PRESIDENT";
    Clipboard.setData(ClipboardData(text: text));
    setState(() => status = "COPIED! Paste in WhatsApp to LGI");
  }

  void exportToExcel() {
    if (attendanceList.isEmpty) {
      setState(() => status = "No attendance yet to export");
      return;
    }
    String csv = "S/N,Full Name,State Code,Date,Time Marked\n";
    for (int i = 0; i < attendanceList.length; i++) {
      csv += "${i + 1},${attendanceList[i].name},${attendanceList[i].code},${attendanceList[i].date},${attendanceList[i].time}\n";
    }
    csv += "\n,,,,\nDL4ALL JALINGO CDS GROUP,,,\nDeveloped by HABIBU ARMAYAU ISAH,TR/26B/1651,DL4ALL PROJECT MANAGER,,\n";
    csv += "Initiated under IDAJILI JOHN OJOCHEGBE,CDS PRESIDENT,DL4ALL JALINGO,,\n";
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
      appBar: AppBar(title: const Text("DL4ALL Leader - Live List"), backgroundColor: Colors.green, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Hotspot Name: DL4ALL-JALINGO", style: TextStyle(fontWeight: FontWeight.bold)),
                  const Text("Password: dl4all123"),
                  Text("Today's Date: ${getTodayDate()}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  const SizedBox(height: 6),
                  Text(status, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Column(
              children: [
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
              ],
            ),
            const SizedBox(height: 12),
            Text("DATE: ${getTodayDate()}  |  PRESENT: ${attendanceList.length} MEMBERS", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.green)),
            const Divider(),
            Expanded(
              child: attendanceList.isEmpty
                  ? const Center(child: Text("No one has marked yet.\nWaiting...", textAlign: TextAlign.center))
                  : ListView.builder(
                      itemCount: attendanceList.length,
                      itemBuilder: (context, i) {
                        final r = attendanceList[i];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(backgroundColor: Colors.green, foregroundColor: Colors.white, child: Text("${i + 1}")),
                            title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text("${r.code}\n${r.date}"),
                            trailing: Text(r.time, style: const TextStyle(fontWeight: FontWeight.bold)),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 8),
            const Center(child: Text("Developed by HABIBU ARMAYAU ISAH | TR/26B/1651\nPresident: IDAJILI JOHN OJOCHEGBE | DL4ALL JALINGO", textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey))),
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
  String status = "";

  void mark() async {
    if (nameController.text.trim().isEmpty || codeController.text.trim().isEmpty) {
      setState(() => status = "Please enter Name and State Code");
      return;
    }
    setState(() => status = "Connecting to DL4ALL-JALINGO...");
    String result = await HotspotService.markAttendance(nameController.text, codeController.text);

    // ADD TO LEADER LIST WITH DATE + TIME
    final now = DateTime.now();
    String nowTime = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
    String todayDate = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
    attendanceList.add(AttendanceRecord(nameController.text.trim().toUpperCase(), codeController.text.trim().toUpperCase(), nowTime, todayDate));

    setState(() => status = "$result\nAdded on $todayDate at $nowTime");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("DL4ALL Member"), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Welcome to DL4ALL Jalingo", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder())),
            const SizedBox(height: 14),
            TextField(controller: codeController, decoration: const InputDecoration(labelText: "State Code e.g TR/25A/1234", border: OutlineInputBorder())),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton(onPressed: mark, child: const Text("MARK MY ATTENDANCE")),
            ),
            const SizedBox(height: 20),
            Text(status, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
      ),
    );
  }
}