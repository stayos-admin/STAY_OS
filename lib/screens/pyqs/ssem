import 'package:flutter/material.dart';
import 'select_subject_screen.dart';
import 'white_tile.dart';

class SelectSemesterScreen extends StatelessWidget {
  final String branch;

  const SelectSemesterScreen({super.key, required this.branch});

  static const Color primaryBlue = Color(0xff0F2854);
  static const Color pageBg = Color(0xffF6F7FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          "$branch - Select Semester",
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: List.generate(6, (i) {
          final sem = "Sem ${i + 1}";
          return WhiteTile(
            title: sem,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SelectSubjectScreen(
                    branch: branch,
                    semester: sem,
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
