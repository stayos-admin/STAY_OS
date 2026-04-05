import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExportService {
  /// 🎓 1. STUDENT MASTER LIST (Includes Password & Balance)
  static Future<void> generateStudentPdf(List<QueryDocumentSnapshot> docs) async {
    final pdf = pw.Document();

    if (docs.isEmpty) return;

    // Load Unicode-compatible fonts (fixes Helvetica warning)
    final regularFont = await PdfGoogleFonts.nunitoRegular();
    final boldFont = await PdfGoogleFonts.nunitoBold();

    final List<Map<String, dynamic>> students = docs
        .map((doc) => doc.data() as Map<String, dynamic>)
        .toList()
      ..sort((a, b) => (a['room']?.toString() ?? '').compareTo(b['room']?.toString() ?? ''));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
        build: (pw.Context context) => [
          _buildHeader("StayOS - STUDENT MASTER LIST (FULL DETAILS)", boldFont),
          pw.SizedBox(height: 10),
          pw.Text(
            "CONFIDENTIAL: INCLUDES PASSWORDS & ACCOUNT BALANCES",
            style: pw.TextStyle(
                color: PdfColors.red900, fontSize: 10, fontWeight: pw.FontWeight.bold, font: boldFont),
          ),
          pw.SizedBox(height: 15),
          pw.TableHelper.fromTextArray(
            headers: ['No.', 'Student Name', 'Room', 'Mobile', 'Password', 'Balance', 'Status'],
            data: List.generate(students.length, (i) {
              final s = students[i];
              return [
                (i + 1).toString(),
                s['name']?.toString() ?? 'N/A',
                s['room']?.toString() ?? 'N/A',
                s['mobile']?.toString() ?? 'N/A',
                s['password']?.toString() ?? 'N/A',
                "Rs. ${s['balance']?.toString() ?? '0'}",
                (s['approved'] == true) ? 'Approved' : 'Pending',
              ];
            }),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
            headerStyle: pw.TextStyle(
                color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10, font: boldFont),
            cellStyle: pw.TextStyle(fontSize: 9, font: regularFont),
            cellAlignments: {
              0: pw.Alignment.center,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.center,
              3: pw.Alignment.center,
              4: pw.Alignment.center,
              5: pw.Alignment.centerRight,
              6: pw.Alignment.center,
            },
            border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          ),
        ],
      ),
    );

    final String fileName =
        'StayOS_Student_Full_Report_${DateTime.now().millisecondsSinceEpoch}';
    await Printing.layoutPdf(name: fileName, onLayout: (format) async => pdf.save());
  }

  /// 🔑 2. STAFF & ADMIN CREDENTIALS (All except students)
  static Future<void> generateStaffPdf() async {
    final pdf = pw.Document();

    try {
      // Load Unicode-compatible fonts (fixes Helvetica warning)
      final regularFont = await PdfGoogleFonts.nunitoRegular();
      final boldFont = await PdfGoogleFonts.nunitoBold();

      final QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection('approved_users').get();

      final List<Map<String, dynamic>> staff = snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .where((user) => user['role'] != 'student')
          .toList()
        ..sort((a, b) =>
            (a['role']?.toString() ?? '').compareTo(b['role']?.toString() ?? ''));

      if (staff.isEmpty) return;

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(24),
          theme: pw.ThemeData.withFont(base: regularFont, bold: boldFont),
          build: (pw.Context context) => [
            _buildHeader("StayOS - STAFF & ADMIN CREDENTIALS", boldFont),
            pw.SizedBox(height: 15),
            pw.TableHelper.fromTextArray(
              headers: ['No.', 'Name', 'Role', 'Mobile', 'Password', 'Approved'],
              data: List.generate(staff.length, (i) {
                final st = staff[i];
                return [
                  (i + 1).toString(),
                  st['name']?.toString() ?? 'N/A',
                  st['role']?.toString().toUpperCase() ?? 'N/A',
                  st['mobile']?.toString() ?? 'N/A',
                  st['password']?.toString() ?? 'N/A',
                  (st['approved'] == true) ? 'YES' : 'NO',
                ];
              }),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
              headerStyle: pw.TextStyle(
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 10,
                  font: boldFont),
              cellStyle: pw.TextStyle(fontSize: 9, font: regularFont),
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
            ),
          ],
        ),
      );

      await Printing.layoutPdf(
          name: 'StayOS_Staff_Credentials', onLayout: (format) async => pdf.save());
    } catch (e) {
      print("Error generating staff PDF: $e");
    }
  }

  /// 🏛️ Reusable Header Widget
  static pw.Widget _buildHeader(String title, pw.Font boldFont) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(title,
            style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue900,
                font: boldFont)),
        pw.Text(
            "Generated: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
      ],
    );
  }
}