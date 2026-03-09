import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'select_semester_screen.dart';
import 'white_tile.dart';

class _PyqDoc {
  final String subject;
  final String year;
  final String examType;
  final String name;
  final String pdfUrl;
  final bool approved;
  final String fileId;

  const _PyqDoc({
    required this.subject,
    required this.year,
    required this.examType,
    required this.name,
    required this.pdfUrl,
    required this.approved,
    required this.fileId,
  });
}

class SelectBranchScreen extends StatefulWidget {
  const SelectBranchScreen({super.key});

  @override
  State<SelectBranchScreen> createState() => _SelectBranchScreenState();
}

class _SelectBranchScreenState extends State<SelectBranchScreen> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  List<_PyqDoc> allDocs = [];
  bool isLoading = true;
  List<_PyqDoc> searchResults = [];

  String? matchedSubjectName;
  final Color themeBlue = const Color(0xff0F2854);

  final branches = ["CSE", "CSA", "CSD", "CSH", "ECE", "ECI"];

  final Map<String, String> subjectAcronyms = {
    "dmgt": "Discrete Maths and Graph Theory",
    "dsa": "Data Structures with Applications",
    "ds": "Data Structures",
    "os": "Operating Systems",
    "dbms": "Database Management Systems",
    "cn": "Computer Networks",
    "toc": "Theory of Computation",
    "cso": "Computer System Organisation",
    "daa": "Design and Analysis of Algorithms",
    "se": "Software Engineering",
    "nlp": "Natural Language Processing",
    "cv": "Computer Vision Techniques",
    "dppl": "Design Principles of Programming Languages",
    "ml": "Machine Learning",
    "ai": "Artificial Intelligence",
    "eee": "Elements of Electrical Engineering",
    "edc": "Electronics Devices and Circuits",
    "oop": "Introduction to Object Oriented Programming",
    "coa": "Computer System Organization",
    "mp": "Microprocessors & Interfacing",
    "cns": "Cryptography and Network Security",
    "de": "Digital Electronics",
    "itw1": "IT Workshop – I",
    "itw2": "IT Workshop – II",
    "comp": "Compilers",
    "calc": "Calculus for Engineers",
    "cds": "Calculus for Data Science",
    "ps": "Probability and Statistics",
    "la": "Introduction to Linear Algebra",
    "nmpt": "Numerical Methods and Probability Theory",
    "mtde": "Matrices, Transform Techniques and Differential Equations",
    "aps": "Advanced Probability and Statistics",
    "apg": "Applied Physics for Gaming",
    "as": "Applied Sciences",
    "cp": "Computer Programming",
    "ap": "Application Programming",
    "wp": "Web Programming",
    "evs": "Environmental Studies",
    "cs": "Communication Skills",
    "ee": "Applied Electronics",
    "mg": "Mechanics & Graphics",
    "hss": "Health, Sports & Safety",
    "ent": "Introduction to Entrepreneurship",
  };

  @override
  void initState() {
    super.initState();
    loadAllDocs();
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  String _parseExamType(String name) {
    final n = name.toLowerCase();
    if (n.contains('s1') || n.contains('sessional 1')) return 'Sessional 1';
    if (n.contains('s2') || n.contains('sessional 2')) return 'Sessional 2';
    if (n.contains('esre') || n.contains('end sem re') || n.contains('re-end') || n.contains('re')) return 'End Sem Re';
    if (n.contains('ms') || n.contains('mid sem') || n.contains('mid')) return 'Mid Sem';
    if (n.contains('es') || n.contains('end sem') || n.contains('end')) return 'End Sem';
    return 'Other';
  }

  Future<void> loadAllDocs() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    final List<_PyqDoc> loaded = [];
    try {
      final db = FirebaseFirestore.instance;
      final filesSnap = await db.collectionGroup('files').get();
      for (final fileDoc in filesSnap.docs) {
        final data = fileDoc.data();
        final pathSegments = fileDoc.reference.path.split('/');
        if (pathSegments.length < 5) continue;
        final name = (data['name'] ?? '').toString().trim();
        final pdfUrl = (data['pdfUrl'] ?? '').toString().trim();
        final approved = data['approved'] == true;
        if (name.isEmpty || pdfUrl.isEmpty || !approved) continue;
        loaded.add(_PyqDoc(
          subject: pathSegments[1],
          year: pathSegments[3],
          examType: _parseExamType(name),
          name: name,
          pdfUrl: pdfUrl,
          approved: approved,
          fileId: fileDoc.id,
        ));
      }
    } catch (e) {
      debugPrint("Error loading: $e");
    }
    if (!mounted) return;
    setState(() {
      allDocs = loaded;
      isLoading = false;
    });
  }

  void onSearch(String value) {
    final raw = value.trim().toLowerCase();
    if (raw.isEmpty) {
      setState(() {
        searchResults = [];
        matchedSubjectName = null;
      });
      return;
    }

    final tokens = raw.split(RegExp(r'\s+'));
    final part0 = tokens[0];
    String? subjFull = subjectAcronyms[part0];

    final results = allDocs.where((doc) {
      final docSubject = doc.subject.toLowerCase();
      final docName = doc.name.toLowerCase();

      return tokens.every((token) {
        String cleanToken = token.replaceAll('-', ' ');
        String alias = cleanToken;
        if (cleanToken == 's1') alias = 'sessional 1';
        if (cleanToken == 's2') alias = 'sessional 2';
        if (cleanToken == 'es') alias = 'end sem';
        if (cleanToken == 'ms') alias = 'mid sem';

        bool subjectMatch = (subjFull != null && docSubject.contains(subjFull.toLowerCase())) || docSubject.contains(cleanToken);
        bool nameMatch = docName.contains(cleanToken) || docName.contains(alias) || docName.replaceAll('_', ' ').contains(cleanToken);
        return subjectMatch || nameMatch;
      });
    }).where((doc) {
      final docName = doc.name.toLowerCase().replaceAll('_', ' ').replaceAll('-', ' ');
      bool passesExamFilter = true;
      if ((raw.contains('s1') || raw.contains('sessional 1')) && !docName.contains('s1') && !docName.contains('sessional 1')) passesExamFilter = false;
      if ((raw.contains('s2') || raw.contains('sessional 2')) && !docName.contains('s2') && !docName.contains('sessional 2')) passesExamFilter = false;
      if ((raw.contains('mid sem') || raw.contains('ms') || raw.contains('mid-sem')) && !docName.contains('mid sem') && !docName.contains('ms')) passesExamFilter = false;
      if ((raw.contains('end sem') || raw.contains('es') || raw.contains('end-sem')) && !docName.contains('end sem') && !docName.contains('es')) passesExamFilter = false;
      if ((raw.contains('re') || raw.contains('re-end') || raw.contains('res') || raw.contains('rees') || raw.contains('esre')) && !docName.contains('re')) passesExamFilter = false;
      return passesExamFilter;
    }).toList();

    results.sort((a, b) => (int.tryParse(b.year) ?? 0).compareTo(int.tryParse(a.year) ?? 0));
    setState(() {
      matchedSubjectName = subjFull;
      searchResults = results;
    });
  }

  Future<void> _openPdf(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not open PDF")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> subjectSuggestions = subjectAcronyms.values.toList();
    final bool isSearching = searchController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xffF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
                ),
                child: Autocomplete<String>(
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) return const Iterable<String>.empty();
                    return subjectSuggestions.where((option) => option.toLowerCase().startsWith(textEditingValue.text.toLowerCase()));
                  },
                  fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                    if (searchController.text != controller.text && !focusNode.hasFocus) {
                      controller.text = searchController.text;
                    }
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      onChanged: (value) {
                        searchController.text = value;
                        onSearch(value);
                      },
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: "Search: dppl s1 2024",
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                        prefixIcon: Icon(Icons.search, color: themeBlue, size: 22),
                        suffixIcon: isSearching ? IconButton(icon: const Icon(Icons.cancel, size: 20), onPressed: () {
                          controller.clear();
                          searchController.clear();
                          onSearch("");
                          focusNode.unfocus();
                        }) : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                      ),
                    );
                  },
                  onSelected: (String selection) {
                    // FIXED: Changed element.values.contains to element.value == selection
                    final acronym = subjectAcronyms.entries.firstWhere((element) => element.value == selection).key;
                    searchController.text = acronym;
                    onSearch(acronym);
                  },
                ),
              ),
            ),
            if (isSearching)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: themeBlue.withOpacity(0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: themeBlue.withOpacity(0.15))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text(matchedSubjectName ?? "Searching all subjects", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: themeBlue), overflow: TextOverflow.ellipsis)),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: themeBlue, borderRadius: BorderRadius.circular(20)), child: Text("${searchResults.length} PAPERS FOUND", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5))),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator(color: themeBlue))
                  : isSearching
                      ? (searchResults.isEmpty ? _buildEmptyState() : ListView.builder(itemCount: searchResults.length, itemBuilder: (_, i) => _buildResultCard(searchResults[i])))
                      : _buildBranchList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text("No matches found", style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildResultCard(_PyqDoc doc) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade100), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2))]),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: themeBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.picture_as_pdf, color: themeBlue, size: 24)),
        title: Text(doc.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: themeBlue)),
        subtitle: Padding(padding: const EdgeInsets.only(top: 4.0), child: Text("${doc.subject} • ${doc.year}", style: TextStyle(fontSize: 12, color: Colors.grey.shade600))),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () => _openPdf(doc.pdfUrl),
      ),
    );
  }

  Widget _buildBranchList() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: branches.map((b) => WhiteTile(title: b, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SelectSemesterScreen(branch: b))))).toList(),
    );
  }
}