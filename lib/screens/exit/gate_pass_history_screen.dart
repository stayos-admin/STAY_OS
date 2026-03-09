import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';

class GatePassHistoryScreen extends StatelessWidget {
  const GatePassHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final mobile = user?['mobile'];

    return Scaffold(
      backgroundColor: const Color(0xffF0F2F5), // WhatsApp background grey
      appBar: AppBar(
        backgroundColor: const Color(0xff142B55),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text("Gate Pass History", style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("exit_passes")
            .where("studentMobile", isEqualTo: mobile)
            .orderBy("exitTime", descending: true) //
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            //
            return Center(child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: SelectableText("Query requires an index: ${snapshot.error}"),
            ));
          }

          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text("No gate pass history found"));

          // --- Grouping Logic for Date Headers ---
          Map<String, List<QueryDocumentSnapshot>> groupedEntries = {};
          for (var doc in docs) {
            final timestamp = doc['exitTime'] as Timestamp?;
            if (timestamp == null) continue;
            
            final date = timestamp.toDate();
            final dateKey = DateFormat('yyyy-MM-dd').format(date);
            
            if (!groupedEntries.containsKey(dateKey)) {
              groupedEntries[dateKey] = [];
            }
            groupedEntries[dateKey]!.add(doc);
          }

          final dateKeys = groupedEntries.keys.toList();

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            itemCount: dateKeys.length,
            itemBuilder: (context, index) {
              final dateKey = dateKeys[index];
              final entries = groupedEntries[dateKey]!;
              
              // Determine header text (Today, Yesterday, or Date)
              final DateTime entryDate = DateTime.parse(dateKey);
              final DateTime now = DateTime.now();
              final String headerTitle;
              
              if (dateKey == DateFormat('yyyy-MM-dd').format(now)) {
                headerTitle = "TODAY";
              } else if (dateKey == DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1)))) {
                headerTitle = "YESTERDAY";
              } else {
                headerTitle = DateFormat('dd MMM yyyy').format(entryDate).toUpperCase();
              }

              return Column(
                children: [
                  // --- WHATSAPP DATE STICKER ---
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
                        ),
                        child: Text(
                          headerTitle,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xff54656f)),
                        ),
                      ),
                    ),
                  ),
                  
                  // --- ENTRIES FOR THIS DATE ---
                  ...entries.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final outTime = data['exitTime'] as Timestamp?;
                    final inTime = data['entryTime'] as Timestamp?;
                    final isOut = data['status'] == 'out'; //

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    data['reason'] ?? "Reason not specified",
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                _statusBadge(isOut),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                _timeColumn("OUT", outTime, const Color(0xffe91e63)),
                                const Spacer(),
                                Container(width: 1, height: 30, color: Colors.grey.shade200),
                                const Spacer(),
                                _timeColumn("IN", inTime, const Color(0xff25d366)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _timeColumn(String label, Timestamp? time, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
        Text(
          time != null ? DateFormat('hh:mm a').format(time.toDate()) : "-- : --",
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xff111b21)),
        ),
      ],
    );
  }

  Widget _statusBadge(bool isOut) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOut ? const Color(0xfffff5f5) : const Color(0xfff0fff4),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isOut ? Colors.red.withOpacity(0.2) : Colors.green.withOpacity(0.2)),
      ),
      child: Text(
        isOut ? "STILL OUT" : "RETURNED",
        style: TextStyle(color: isOut ? Colors.red : Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}