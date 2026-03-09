import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/auth_service.dart';
import '../../utils/cloudinary_upload.dart';

class PyqListScreen extends StatefulWidget {
  final String subject;
  final String year;
  final String? examFilter;

  const PyqListScreen({
    super.key,
    required this.subject,
    required this.year,
    this.examFilter,
  });

  @override
  State<PyqListScreen> createState() => _PyqListScreenState();
}

class _PyqListScreenState extends State<PyqListScreen> {
  static const Color primaryBlue = Color(0xff0F2854);
  static const Color pageBg = Color(0xffF6F7FB);
  bool _isUploading = false; // Track upload state

  static const Map<String, List<String>> _examTokens = {
    'sessional 1': ['s1', 'sessional 1', 'sessional1'],
    'sessional 2': ['s2', 'sessional 2', 'sessional2'],
    'mid-sem': ['mid sem', 'mid-sem', 'midsem'],
    'end-sem': ['es', 'end sem', 'endsem', 'end-sem'],
    're-end_sem': ['esre', 're-end sem', 'end sem re', 're-end_sem'],
  };

  bool _matchesExam(String name) {
    if (widget.examFilter == null) return true;
    final nameLower = name.toLowerCase();
    final filterLower = widget.examFilter!.toLowerCase();
    if (nameLower.contains(filterLower)) return true;
    final tokens = _examTokens[filterLower];
    if (tokens != null) {
      for (final token in tokens) {
        final regex = RegExp(r'(^|\s)' + RegExp.escape(token) + r'(\s|$)', caseSensitive: false);
        if (regex.hasMatch(nameLower)) return true;
      }
    }
    return false;
  }

  Color _examColor(String? filter) {
    switch ((filter ?? '').toLowerCase()) {
      case 'sessional 1': return const Color(0xFF2E7D32);
      case 'sessional 2': return const Color(0xFF1565C0);
      case 'mid-sem': return const Color(0xFF00838F);
      case 'end-sem': return const Color(0xFFE65100);
      case 're-end_sem': return const Color(0xFF6A1B9A);
      default: return primaryBlue;
    }
  }

  Future<void> _openPdf(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not open PDF")));
    }
  }

  Future<void> _deleteFile(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete PYQ?"),
        content: const Text("Are you sure you want to remove this paper permanently?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Delete", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance.collection('global_pyqs').doc(widget.subject).collection('years').doc(widget.year).collection('files').doc(docId).delete();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Deleted successfully")));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Delete failed: $e")));
      }
    }
  }

  Future<void> _upload() async {
    try {
      final user = AuthService.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please login again")));
        return;
      }

      final String role = user['role'].toString().toLowerCase();
      final String mobile = user['mobile'];
      String selectedExam = 'Sessional 1';

      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Select Paper Type", style: TextStyle(fontWeight: FontWeight.w700)),
            content: DropdownButtonFormField<String>(
              value: selectedExam,
              items: ['Sessional 1', 'Sessional 2', 'Mid-Sem', 'End-Sem', 'Re-End_Sem']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setDialogState(() => selectedExam = val!),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF6F7FB),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Next", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );

      if (ok != true) return;

      const pdfType = XTypeGroup(label: 'PDF', extensions: ['pdf']);
      final XFile? file = await openFile(acceptedTypeGroups: [pdfType]);
      if (file == null) return;

      setState(() => _isUploading = true); // Start Loading
      final String folderPath = "pyqs/${widget.subject}/${widget.year}";

      String? pdfUrl;
      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        pdfUrl = await uploadPdfToCloudinary(bytes, folderPath);
      } else {
        pdfUrl = await uploadPdfToCloudinary(File(file.path), folderPath);
      }

      if (pdfUrl == null) {
        setState(() => _isUploading = false);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Upload failed")));
        return;
      }

      final paperData = {
        'name': '$selectedExam ${widget.year}', 
        'pdfUrl': pdfUrl,
        'uploadedBy': mobile,
        'approved': ['admin', 'warden', 'guard', 'pyqhandler'].contains(role),
        'uploadedAt': FieldValue.serverTimestamp(),
      };

      if (paperData['approved'] == true) {
        await FirebaseFirestore.instance.collection('global_pyqs').doc(widget.subject).collection('years').doc(widget.year).collection('files').add(paperData);
      } else {
        await FirebaseFirestore.instance.collection('pyq_pending').add({...paperData, 'subject': widget.subject, 'year': widget.year});
      }

      setState(() => _isUploading = false); // Stop Loading
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Success ✓")));

    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final bool isPyqHandler = user != null && user['role'].toString().toLowerCase() == 'pyqhandler';
    final accentColor = _examColor(widget.examFilter);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: pageBg,
          appBar: AppBar(
            backgroundColor: primaryBlue,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.subject, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(widget.examFilter != null ? '${widget.examFilter}  ·  ${widget.year}' : widget.year, style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 11)),
              ],
            ),
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('global_pyqs').doc(widget.subject).collection('years').doc(widget.year).collection('files').orderBy('uploadedAt', descending: true).snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (!snap.hasData || snap.data!.docs.isEmpty) return _buildEmpty();

              final filtered = snap.data!.docs.where((doc) => _matchesExam((doc.data() as Map)['name'] ?? '')).toList();
              if (filtered.isEmpty) return _buildEmpty(message: 'No ${widget.examFilter ?? ''} papers for ${widget.year}');

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final doc = filtered[index];
                  final data = doc.data() as Map<String, dynamic>;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 2))]),
                    child: ListTile(
                      onTap: () => data['pdfUrl'] != null ? _openPdf(data['pdfUrl']) : null,
                      contentPadding: const EdgeInsets.all(14),
                      leading: Container(width: 48, height: 48, decoration: BoxDecoration(color: accentColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.picture_as_pdf_rounded, color: accentColor, size: 26)),
                      title: Text(data['name'] ?? 'Unnamed', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: Color(0xFF1A1A2E))),
                      subtitle: Row(
                        children: [
                          Icon(Icons.person_outline_rounded, size: 13, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(data['uploadedBy'] ?? 'Unknown', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                          if (data['approved'] != true) ...[
                            const SizedBox(width: 8),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.orange.withOpacity(0.12), borderRadius: BorderRadius.circular(6)), child: Text('Pending', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.orange.shade700))),
                          ],
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isPyqHandler) IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22), onPressed: () => _deleteFile(doc.id)),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: primaryBlue,
            onPressed: _isUploading ? null : _upload,
            icon: const Icon(Icons.upload_rounded, color: Colors.white),
            label: const Text('Upload PYQ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ),
        if (_isUploading)
          Container(
            color: Colors.black45,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text("Uploading PDF...", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmpty({String? message}) {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.folder_open_rounded, size: 60, color: Colors.grey.shade300), const SizedBox(height: 14), Text(message ?? 'No PYQs uploaded yet', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey.shade500)), const SizedBox(height: 6), Text('Be the first to upload!', style: TextStyle(fontSize: 13, color: Colors.grey.shade400))]));
  }
}