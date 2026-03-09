import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final complaintController = TextEditingController();
  String selectedCategory = "Food";

  final List<String> categories = ["Food", "Room", "Washroom"];

  static const Color primary = Color(0xff0F2854);

  // 📅 Date Label Logic
  String getDateLabel(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return "Today";
    }

    return "${date.day}-${date.month}-${date.year}";
  }

  // 🎨 Category Color
  Color getCategoryColor(String category) {
    switch (category) {
      case "Food":
        return Colors.orange;
      case "Room":
        return Colors.blue;
      case "Washroom":
        return Colors.green;
      default:
        return primary;
    }
  }

  Future<void> submitComplaint() async {
    final user = AuthService.currentUser;
    if (complaintController.text.trim().isEmpty) return;

    await FirebaseFirestore.instance.collection('complaints').add({
      "name": user?['name'],
      "room": user?['room'],
      "mobile": user?['mobile'],
      "category": selectedCategory,
      "complaint": complaintController.text.trim(),
      "timestamp": FieldValue.serverTimestamp(),
    });

    complaintController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Complaints",
          style: TextStyle(color: Colors.white),
        ),
      ),

      floatingActionButton: AuthService.isStudent()
          ? FloatingActionButton(
              backgroundColor: primary,
              child: const Icon(Icons.add, color: Colors.white),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => _buildComplaintDialog(),
                );
              },
            )
          : null,

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('complaints')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No complaints yet"));
          }

          DateTime? lastDate;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data =
                  docs[index].data() as Map<String, dynamic>;

              final timestamp = data['timestamp'];
              if (timestamp == null) return const SizedBox();

              final dt = (timestamp as Timestamp).toDate();
              final dateOnly = DateTime(dt.year, dt.month, dt.day);

              bool showDate = false;

              if (lastDate == null ||
                  dateOnly.isBefore(lastDate!)) {
                showDate = true;
                lastDate = dateOnly;
              }

              final categoryColor =
                  getCategoryColor(data['category']);

              return Column(
                children: [

                  // 🗓 Date Divider (WhatsApp style)
                  if (showDate)
                    Container(
                      margin:
                          const EdgeInsets.symmetric(vertical: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: Text(
                        getDateLabel(dt),
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                  // 📦 Complaint Card
                  Container(
                    margin:
                        const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black
                              .withOpacity(0.03),
                          blurRadius: 6,
                          offset:
                              const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        // 👤 Name LEFT | 🏷 Category RIGHT
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "${data['name']} • ${data['room']}",
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.w600,
                                  fontSize: 15,
                                  color: primary,
                                ),
                              ),
                            ),

                            Container(
                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                          horizontal: 10,
                                          vertical: 4),
                              decoration:
                                  BoxDecoration(
                                color: categoryColor
                                    .withOpacity(0.15),
                                borderRadius:
                                    BorderRadius
                                        .circular(8),
                              ),
                              child: Text(
                                data['category'],
                                style: TextStyle(
                                  color:
                                      categoryColor,
                                  fontWeight:
                                      FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 4),

                        // 📱 Mobile
                        Text(
                          data['mobile'] ?? '',
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // 📝 Complaint Text
                        Text(
                          data['complaint'],
                          style:
                              const TextStyle(fontSize: 14),
                        ),

                        const SizedBox(height: 8),

                        // ⏰ Time Right
                        Align(
                          alignment:
                              Alignment.centerRight,
                          child: Text(
                            "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}",
                            style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildComplaintDialog() {
    return AlertDialog(
      title: const Text("New Complaint"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            value: selectedCategory,
            items: categories
                .map((e) => DropdownMenuItem(
                      value: e,
                      child: Text(e),
                    ))
                .toList(),
            onChanged: (val) {
              setState(() {
                selectedCategory = val!;
              });
            },
            decoration:
                const InputDecoration(labelText: "Category"),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: complaintController,
            maxLines: 4,
            decoration: const InputDecoration(
                hintText: "Enter complaint"),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            await submitComplaint();
            Navigator.pop(context);
          },
          child: const Text("Submit"),
        ),
      ],
    );
  }
}
