import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'select_year_screen.dart';

class SelectSubjectScreen extends StatelessWidget {
  final String branch;
  final String semester;

  const SelectSubjectScreen({
    super.key,
    required this.branch,
    required this.semester,
  });

  static const Color primaryBlue = Color(0xff0F2854);
  static const Color pageBg = Color(0xffF6F7FB);

  @override
  Widget build(BuildContext context) {
    // 🔥 Normalize semester (convert "Sem 2" to "Sem2")
    final String normalizedSemester =
        semester.replaceAll(" ", "").trim();

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: const Text(
          "Select Subject",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('global_pyqs')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primaryBlue));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No subjects available",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          final subjects = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            if (!data.containsKey('branches')) return false;

            final branchesMap =
                data['branches'] as Map<String, dynamic>;

            if (!branchesMap.containsKey(branch)) return false;

            final semesterList = branchesMap[branch];

            if (semesterList is List) {
              return semesterList
                  .map((e) => e.toString().replaceAll(" ", "").trim())
                  .contains(normalizedSemester);
            }

            return false;
          }).toList();

          if (subjects.isEmpty) {
            return const Center(
              child: Text(
                "No subjects available for this semester",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              final data =
                  subjects[index].data() as Map<String, dynamic>;

              final subjectName = data['subject'] ?? "Unknown Subject";

              // Updated UI with Whitish Background and Themed leading icon
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade100),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryBlue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.menu_book_rounded, color: primaryBlue, size: 22),
                  ),
                  title: Text(
                    subjectName,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SelectYearScreen(subject: subjectName),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}