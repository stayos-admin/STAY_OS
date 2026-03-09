import 'package:flutter/material.dart';
import '../../services/auth_service.dart'; // Import your auth service
import 'pyq_list_screen.dart';
import 'white_tile.dart';

class SelectYearScreen extends StatefulWidget {
  final String subject;
  const SelectYearScreen({super.key, required this.subject});

  @override
  State<SelectYearScreen> createState() => _SelectYearScreenState();
}

class _SelectYearScreenState extends State<SelectYearScreen> {
  static const Color primaryBlue = Color(0xff0F2854);
  static const Color pageBg = Color(0xffF6F7FB);

  // List of years
  List<String> years = ["2026", "2025", "2024", "2023", "2022"];

  // ===================== ADD NEW YEAR DIALOG =====================
  void _addNewYear() {
    final TextEditingController yearCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Year"),
        content: TextField(
          controller: yearCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: "Eg: 2021",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
            onPressed: () {
              String val = yearCtrl.text.trim();
              if (val.isNotEmpty) {
                setState(() {
                  if (!years.contains(val)) {
                    years.add(val);
                    // Keep the years in descending order (newest first)
                    years.sort((a, b) => b.compareTo(a));
                  }
                });
                Navigator.pop(context);
              }
            },
            child: const Text("Add", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Get the current user role from your AuthService
    final user = AuthService.currentUser;
    final String role = user?['role']?.toString().toLowerCase() ?? 'user';

    // 2. Define who can see the 'Plus' button (matching your PyqListScreen logic)
    final bool canAddYear = ['admin', 'warden', 'guard', 'pyqhandler'].contains(role);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.subject,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      // 3. Conditionally show the FAB based on role
      floatingActionButton: canAddYear
          ? FloatingActionButton(
              backgroundColor: primaryBlue,
              onPressed: _addNewYear,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: years.map((y) {
          return WhiteTile(
            title: y,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PyqListScreen(
                    subject: widget.subject,
                   
                    year: y,
                  ),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}