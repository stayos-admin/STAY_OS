import 'package:flutter/material.dart';

class PyqApprovalScreen extends StatelessWidget {
  const PyqApprovalScreen({super.key});

  static const Color primaryBlue = Color(0xff0F2854);
  static const Color pageBg = Color(0xffF6F7FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,

      appBar: AppBar(
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "PYQ Approval",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _ApprovalTile(
            subject: "Data Structures",
            year: "2023",
            uploadedBy: "Ujjwal Meghawale",
          ),
          _ApprovalTile(
            subject: "Operating Systems",
            year: "2022",
            uploadedBy: "Rahul Patil",
          ),
          _ApprovalTile(
            subject: "DBMS",
            year: "2021",
            uploadedBy: "Aman Verma",
          ),
        ],
      ),
    );
  }
}

/* ---------- APPROVAL TILE (WHITE + 3D) ---------- */

class _ApprovalTile extends StatelessWidget {
  final String subject;
  final String year;
  final String uploadedBy;

  const _ApprovalTile({
    required this.subject,
    required this.year,
    required this.uploadedBy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        elevation: 3,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            // later: open PDF preview / approve-reject page
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.picture_as_pdf, color: Color(0xff0F2854)),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Year $year • Uploaded by $uploadedBy",
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
