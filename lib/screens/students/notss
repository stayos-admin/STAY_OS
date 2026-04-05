import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../../services/export_service.dart'; // Ensure this service file is created
import 'student_details_screen.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  String selectedFloor = 'Floor 2';
  String searchText = '';
  final TextEditingController searchController = TextEditingController();

  String? floorFromRoom(String room) {
    if (room.startsWith('A')) return 'Floor 1';
    if (room.startsWith('B')) return 'Floor 2';
    if (room.startsWith('C')) return 'Floor 3';
    if (room.startsWith('D')) return 'Floor 4';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Students",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          // 🛡️ PDF Export Buttons (Only for Accountant or Warden)
          if (AuthService.isAccountant() || AuthService.isWarden()) ...[
            // Button for Student List (Full Details)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('approved_users')
                  .where('role', isEqualTo: 'student')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                return IconButton(
                  icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                  tooltip: "Export Students",
                  onPressed: () {
                    ExportService.generateStudentPdf(snapshot.data!.docs);
                  },
                );
              },
            ),
            // Button for Staff Credentials (All except students)
            IconButton(
              icon: const Icon(Icons.badge_outlined, color: Colors.white),
              tooltip: "Export Staff",
              onPressed: () {
                ExportService.generateStaffPdf();
              },
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Search
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: searchController,
                onChanged: (v) {
                  setState(() {
                    searchText = v.toLowerCase();
                  });
                },
                decoration: const InputDecoration(
                  icon: Icon(Icons.search),
                  hintText: "Search student",
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // 🧱 Floors
            Row(
              children: ["Floor 1", "Floor 2", "Floor 3", "Floor 4"].map((f) {
                final selected = selectedFloor == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    showCheckmark: false,
                    label: Row(
                      children: [
                        if (selected)
                          const Icon(Icons.check,
                              size: 16, color: Colors.white),
                        if (selected) const SizedBox(width: 4),
                        Text(
                          f,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : const Color(0xff0F2854),
                          ),
                        ),
                      ],
                    ),
                    selected: selected,
                    backgroundColor: Colors.white,
                    selectedColor: const Color(0xff0F2854),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: const Color(0xff0F2854),
                        width: selected ? 0 : 1,
                      ),
                    ),
                    onSelected: (_) {
                      setState(() {
                        selectedFloor = f;
                      });
                    },
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // 🔥 Students grouped by room
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('approved_users')
                    .where('role', isEqualTo: 'student')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final Map<String, List<Map<String, dynamic>>> rooms = {};

                  for (var doc in snapshot.data!.docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    final room = data['room'] ?? '';
                    final name = (data['name'] ?? '').toString();

                    final floor = floorFromRoom(room);
                    if (floor != selectedFloor) continue;

                    if (searchText.isNotEmpty &&
                        !name.toLowerCase().contains(searchText)) continue;

                    rooms.putIfAbsent(room, () => []);
                    rooms[room]!.add(data);
                  }

                  return ListView(
                    children: rooms.entries.map((entry) {
                      final room = entry.key;
                      final students = entry.value;
                      final floor = floorFromRoom(room)!;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white, // ✅ white main box
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🔵 ROOM HEADER STRIP
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xffEEF4FB),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const CircleAvatar(
                                    backgroundColor: Color(0xffD6E4F5),
                                    child: Icon(
                                      Icons.home,
                                      color: Color(0xff5C6F91),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    "Room $room • $floor",
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xff0F2854),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // 👥 STUDENTS
                            ...students.map((s) {
                              return GestureDetector(
                                onTap: AuthService.isWarden() || AuthService.isAccountant()
                                    ? () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                StudentDetailsScreen(
                                                    mobile: s['mobile']),
                                          ),
                                        );
                                      }
                                    : null,
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                        0xffF3F7FC), // ✅ soft blue row
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      const CircleAvatar(
                                        backgroundColor: Color(0xffE8F0FA),
                                        child: Icon(Icons.person,
                                            color: Color(0xff5C6F91)),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        s['name'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          color: Color(0xff0F2854),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}