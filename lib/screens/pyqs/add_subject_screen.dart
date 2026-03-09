import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  // Main controller that holds the data
  final TextEditingController subjectController = TextEditingController();
  bool isLoading = false;

  static const Color primaryBlue = Color(0xff0F2854);
  static const Color accentBlue = Color(0xff1E4282);
  static const Color pageBg = Color(0xffF6F7FB);

  final List<String> branches = ["CSE", "CSD", "CSA", "CSH", "ECE", "ECI"];

  final Map<String, String> subjectAcronyms = {
    "dmgt": "Discrete Maths and Graph Theory",
    "dsa": "Data Structures",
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
    "ml": "Machine Learning",
    "ai": "Artificial Intelligence",
    "eee": "Elements of Electrical Engineering",
    "edc": "Electronics Devices and Circuits",
    "oop": "Introduction to Object Oriented Programming",
    "coa": "Computer Architecture and Organization",
  };

  final List<String> existingSubjectNames = [
    "Calculus for Engineers", "Elements of Electrical Engineering", "Applied Sciences",
    "Computer Programming", "Electronics Devices and Circuits", "Health, Sports & Safety",
    "Environmental Studies", "Matrices, Transform Techniques and Differential Equations",
    "Digital Electronics", "Data Structures", "Application Programming", "Communication Skills",
    "Mechanics & Graphics", "Numerical Methods and Probability Theory",
    "Introduction to Object Oriented Programming", "Computer System Organisation",
    "Data Structures with Applications", "IT Workshop – I", "Microprocessors & Interfacing",
    "Design and Analysis of Algorithms", "Software Engineering", "Operating Systems",
    "Design Principles of Programming Languages", "Discrete Maths and Graph Theory",
    "IT Workshop – II", "Database Management Systems", "Computer Networks",
    "Theory of Computation", "Compilers", "Cryptography and Network Security",
    "Calculus for Data Science", "Conversational AI", "AI, Ethics and Society",
    "Applied Electronics", "Probability and Statistics", "Introduction to Linear Algebra",
    "Foundations of Computing", "Introduction to Entrepreneurship", "AI-ML Workshop – I",
    "Machine Learning", "Data Handling and Visualization", "AI-ML Workshop – II",
    "Artificial Intelligence", "Natural Language Processing", "Computer Vision Techniques",
    "Reinforcement Learning", "Neural Networks and Deep Learning", "Parallel and Distributed Computing",
    "Optimization Techniques in ML", "Introduction to Data and Analytics", "Professional Ethics",
    "Web Programming", "Advanced Probability and Statistics", "Tools and Practices for Data Science – I",
    "Sensor Data Analytics", "Web Analytics", "Tools and Practices for Data Science – II",
    "Data Privacy and Security", "Tools and Practices for Data Science – III",
    "Computer Vision and Deep Learning", "Big Data Analytics", "Data Mining and Warehousing",
    "Design Thinking", "Introduction to Gaming", "Introduction to HCI", "Applied Physics for Gaming",
    "Game Development Design Thinking", "Gamification for Learning", "Computer Architecture and Organization",
    "Human Computer Interaction", "Software Engineering and Game Testing", "Computer Graphics",
    "UI and UX Design", "Augmented & Virtual Reality", "GPU Computing", "2D & 3D Game Development"
  ].toSet().toList();

  List<Map<String, String>> branchSemList = [
    {"branch": "CSE", "semester": "Sem 1"}
  ];

  void _resetForm() {
    subjectController.clear();
    setState(() {
      branchSemList = [{"branch": "CSE", "semester": "Sem 1"}];
    });
  }

  Future<void> addSubject() async {
    String rawInput = subjectController.text.trim();
    final String subjectName = subjectAcronyms[rawInput.toLowerCase()] ?? rawInput;
    final String docId = subjectName.replaceAll("/", "-");

    if (subjectName.isEmpty) {
      _showSnack("Please enter a subject name");
      return;
    }

    setState(() => isLoading = true);

    try {
      DocumentReference docRef = FirebaseFirestore.instance.collection("global_pyqs").doc(docId);
      DocumentSnapshot docSnap = await docRef.get();

      Map<String, dynamic> branchesToUpload = {};

      for (var item in branchSemList) {
        String selectedBranch = item["branch"]!;
        String selectedSem = item["semester"]!;

        if (docSnap.exists) {
          Map<String, dynamic> data = docSnap.data() as Map<String, dynamic>;
          Map<String, dynamic> existingBranches = data['branches'] ?? {};

          if (existingBranches.containsKey(selectedBranch)) {
            _showSnack("Already exists for branch: $selectedBranch");
            setState(() => isLoading = false);
            return; 
          }
        }
        branchesToUpload[selectedBranch] = [selectedSem];
      }

      await docRef.set({
        "subject": subjectName,
        "branches": branchesToUpload,
        "updatedAt": FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        _showSnack("Successfully added: $subjectName");
        _resetForm();
      }
    } catch (e) {
      _showSnack("Error: ${e.toString()}");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryBlue,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Create New Subject", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Subject Details",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryBlue)),
                  const SizedBox(height: 12),

                  // --- UPDATED AUTOCOMPLETE ---
                  Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      final input = textEditingValue.text.toLowerCase().trim();
                      if (input.isEmpty) return const Iterable<String>.empty();
                      List<String> matches = [];
                      subjectAcronyms.forEach((short, full) {
                        if (short.contains(input)) matches.add(full);
                      });
                      matches.addAll(existingSubjectNames.where((option) =>
                          option.toLowerCase().contains(input)));
                      return matches.toSet();
                    },
                    onSelected: (selection) {
                      subjectController.text = selection;
                      FocusScope.of(context).unfocus(); // Close keyboard
                    },
                    fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                      // Fix: Sync the internal controller with our persistent controller
                      if (controller.text != subjectController.text) {
                        controller.text = subjectController.text;
                      }

                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        onChanged: (val) => subjectController.text = val,
                        decoration: InputDecoration(
                          labelText: "Subject Name (e.g. DMGT)",
                          prefixIcon: const Icon(Icons.book_outlined, color: primaryBlue),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12), 
                            borderSide: BorderSide.none
                          ),
                        ),
                      );
                    },
                  ),
                  // ----------------------------

                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Branch & Semester Mapping",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryBlue)),
                      TextButton.icon(
                        onPressed: () => setState(() => branchSemList.add({"branch": "CSE", "semester": "Sem 1"})),
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        label: const Text("Add More"),
                        style: TextButton.styleFrom(foregroundColor: accentBlue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: branchSemList.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: branchSemList[index]["branch"],
                                  items: branches.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                  onChanged: (v) {
                                    setState(() => branchSemList[index]["branch"] = v!);
                                  },
                                  decoration: const InputDecoration(labelText: "Branch", border: InputBorder.none, prefixIcon: Icon(Icons.school)),
                                ),
                              ),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: branchSemList[index]["semester"],
                                  items: List.generate(8, (i) => "Sem ${i + 1}").map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                  onChanged: (v) {
                                    setState(() => branchSemList[index]["semester"] = v!);
                                  },
                                  decoration: const InputDecoration(labelText: "Sem", border: InputBorder.none, prefixIcon: Icon(Icons.calendar_today)),
                                ),
                              ),
                              if (branchSemList.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => setState(() => branchSemList.removeAt(index)),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))]),
            child: _buildButton(
              onPressed: isLoading ? null : addSubject,
              label: "SAVE SUBJECT",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({required VoidCallback? onPressed, String? label}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue, foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: onPressed,
        child: isLoading 
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
            : Text(label!, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}