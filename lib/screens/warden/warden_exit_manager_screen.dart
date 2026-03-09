import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:sticky_headers/sticky_headers.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class WardenExitManagerScreen extends StatefulWidget {
  const WardenExitManagerScreen({super.key});

  @override
  State<WardenExitManagerScreen> createState() =>
      _WardenExitManagerScreenState();
}

class _WardenExitManagerScreenState extends State<WardenExitManagerScreen> {
  bool isRegularView = true;

  final Color primaryBlue = const Color(0xFF142B55);
  final Color statusRed = const Color(0xFFD32F2F);
  final Color statusGreen = const Color(0xFF2E7D32);
  final Color pendingOrange = Colors.orange;

  bool isGuard = false;

  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    if (AuthService.currentRole == "guard") {
      isGuard = true;
    }
  }

  void logout() {
    AuthService.logout();
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false);
  }

  Future<void> updateStatus(String docId, String newStatus) async {
    Map<String, dynamic> updateData = {"status": newStatus};

    if (newStatus == "out") {
      updateData["exitTime"] = FieldValue.serverTimestamp();
    }

    if (newStatus == "entered") {
      updateData["entryTime"] = FieldValue.serverTimestamp();
    }

    await FirebaseFirestore.instance
        .collection("exit_passes")
        .doc(docId)
        .update(updateData);
  }

  /// DATE LABEL (Today / Yesterday)
  String getDateLabel(DateTime date) {
    DateTime today = DateTime.now();
    DateTime yesterday = today.subtract(const Duration(days: 1));

    if (DateFormat('yyyyMMdd').format(date) ==
        DateFormat('yyyyMMdd').format(today)) {
      return "Today";
    }

    if (DateFormat('yyyyMMdd').format(date) ==
        DateFormat('yyyyMMdd').format(yesterday)) {
      return "Yesterday";
    }

    return DateFormat('dd MMM yyyy').format(date);
  }

  /// SAFE TIMESTAMP
  Timestamp getSafeTimestamp(Map<String, dynamic> data) {
    return data['requestTime'] ??
        data['exitTime'] ??
        data['entryTime'] ??
        Timestamp.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        title: const Text("Exit Manager"),
        actions: isGuard
            ? [IconButton(icon: const Icon(Icons.logout), onPressed: logout)]
            : null,
      ),
      body: Column(
        children: [

          /// SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search name / room / mobile",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (val) {
                setState(() {
                  searchQuery = val.toLowerCase();
                });
              },
            ),
          ),

          /// TOGGLE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30)),
              child: Row(
                children: [
                  _tabItem(
                      "Regular",
                      isRegularView,
                      () => setState(() => isRegularView = true)),
                  _tabItem(
                      "Long Exit",
                      !isRegularView,
                      () => setState(() => isRegularView = false)),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          /// LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("exit_passes")
                  .where("type", isEqualTo: isRegularView ? "regular" : "long")
                  .snapshots(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                List docs = snapshot.data!.docs;

                /// SEARCH FILTER
                docs = docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;

                  String combined =
                      "${data['studentName'] ?? ''} "
                      "${data['roomNo'] ?? ''} "
                      "${data['studentMobile'] ?? ''}"
                          .toLowerCase();

                  return combined.contains(searchQuery);
                }).toList();

                /// SORT BY TIME
                docs.sort((a, b) {
                  Timestamp ta =
                      getSafeTimestamp(a.data() as Map<String, dynamic>);
                  Timestamp tb =
                      getSafeTimestamp(b.data() as Map<String, dynamic>);
                  return tb.compareTo(ta);
                });

                /// GROUP BY DATE
                Map<String, List> grouped = {};

                for (var doc in docs) {
                  var data = doc.data() as Map<String, dynamic>;

                  Timestamp t = getSafeTimestamp(data);

                  DateTime date = t.toDate();

                  String label = getDateLabel(date);

                  grouped.putIfAbsent(label, () => []);
                  grouped[label]!.add(doc);
                }

                return ListView(
                  children: grouped.entries.map((entry) {

                    return StickyHeader(
                      header: Container(
                        color: const Color(0xFFF4F5F7),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                      ),
                      content: Column(
                        children: entry.value
                            .map((doc) => buildExitCard(
                                doc.data() as Map<String, dynamic>, doc.id))
                            .toList(),
                      ),
                    );

                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabItem(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: active ? primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  color: active ? Colors.white : primaryBlue,
                  fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget buildExitCard(Map<String, dynamic> data, String docId) {

    String status = data['status'] ?? "";

    bool pendingOut = status == "pending_out";
    bool pendingIn = status == "pending_in";
    bool out = status == "out";

    String student = data['studentName'] ?? "Student";
    String mobile = data['studentMobile'] ?? "";
    String room = data['roomNo']?.toString() ?? "--";

    String reason = data['reason'] ?? "--";

    Timestamp? requestTime = data['requestTime'];
    Timestamp? exitTime = data['exitTime'];
    Timestamp? entryTime = data['entryTime'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(student,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 18)),
                  Text("Room: $room | $mobile",
                      style:
                          const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
              _statusBadge(status),
            ],
          ),

          const Divider(),

          Text("Reason: $reason"),

          const SizedBox(height: 8),

          _timeRow("Requested:", requestTime),
          _timeRow("Left Hostel:", exitTime),
          _timeRow("Returned:", entryTime),

          if (pendingOut)
            _actionButton("APPROVE EXIT", primaryBlue,
                () => updateStatus(docId, "out")),

          if (pendingIn)
            _actionButton("APPROVE ENTRY", statusGreen,
                () => updateStatus(docId, "entered")),

          if (isRegularView && out)
            _actionButton("MARK AS ENTERED", statusGreen,
                () => updateStatus(docId, "entered")),
        ],
      ),
    );
  }

  Widget _actionButton(String label, Color color, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: color),
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
    );
  }

  Widget _timeRow(String label, Timestamp? time) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(time != null
            ? DateFormat('dd MMM hh:mm a').format(time.toDate())
            : "--"),
      ],
    );
  }

  Widget _statusBadge(String status) {
    Color c = status.contains("pending")
        ? pendingOrange
        : (status == "out" ? statusRed : statusGreen);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: c.withOpacity(.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.replaceAll("_", " ").toUpperCase(),
          style: TextStyle(color: c, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }
}