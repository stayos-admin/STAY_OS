import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> seedSubjects() async {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  
  final subjects = [

    // ===================== CSD (Data Science & Analytics) =====================
    // ===================== SEM 1 =====================
    {
      "name": "Calculus for Data Science",
      "branches": ["CSD"],
      "semesters": ["Sem 1"],
    },
    {
      "name": "Introduction to Data and Analytics",
      "branches": ["CSD"],
      "semesters": ["Sem 1"],
    },
    {
      "name": "Professional Ethics",
      "branches": ["CSD"],
      "semesters": ["Sem 1"],
    },
    {
      "name": "Computer Programming",
      "branches": ["CSD"],
      "semesters": ["Sem 1"],
    },
    {
      "name": "Communication Skills",
      "branches": ["CSD"],
      "semesters": ["Sem 1"],
    },
    {
      "name": "Health, Sports & Safety",
      "branches": ["CSD"],
      "semesters": ["Sem 1"],
    },
    {
      "name": "Environmental Studies",
      "branches": ["CSD"],
      "semesters": ["Sem 1"],
    },
    // ===================== SEM 2 =====================
    {
      "name": "Introduction to Linear Algebra",
      "branches": ["CSD"],
      "semesters": ["Sem 2"],
    },
    {
      "name": "Probability and Statistics",
      "branches": ["CSD"],
      "semesters": ["Sem 2"],
    },
    {
      "name": "Data Structures",
      "branches": ["CSD"],
      "semesters": ["Sem 2"],
    },
    {
      "name": "Web Programming",
      "branches": ["CSD"],
      "semesters": ["Sem 2"],
    },
    {
      "name": "Applied Electronics",
      "branches": ["CSD"],
      "semesters": ["Sem 2"],
    },
    {
      "name": "Introduction to Entrepreneurship",
      "branches": ["CSD"],
      "semesters": ["Sem 2"],
    },
    // ===================== SEM 3 =====================
    {
      "name": "Advanced Probability and Statistics",
      "branches": ["CSD"],
      "semesters": ["Sem 3"],
    },
    {
      "name": "Introduction to Object Oriented Programming",
      "branches": ["CSD"],
      "semesters": ["Sem 3"],
    },
    {
      "name": "Discrete Maths and Graph Theory",
      "branches": ["CSD"],
      "semesters": ["Sem 3"],
    },
    {
      "name": "Data Structures with Applications",
      "branches": ["CSD"],
      "semesters": ["Sem 3"],
    },
    {
      "name": "Tools and Practices for Data Science – I",
      "branches": ["CSD"],
      "semesters": ["Sem 3"],
    },
    {
      "name": "Data Handling and Visualization",
      "branches": ["CSD"],
      "semesters": ["Sem 3"],
    },
    // ===================== SEM 4 =====================
  
  
    {
      "name": "Sensor Data Analytics",
      "branches": ["CSD"],
      "semesters": ["Sem 4"],
    },
   
    {
      "name": "Web Analytics",
      "branches": ["CSD"],
      "semesters": ["Sem 4"],
    },
    {
      "name": "Tools and Practices for Data Science – II",
      "branches": ["CSD"],
      "semesters": ["Sem 4"],
    },
    // ===================== SEM 5 =====================
    {
      "name": "Machine Learning",
      "branches": ["CSD"],
      "semesters": ["Sem 5"],
    },
    {
      "name": "Data Privacy and Security",
      "branches": ["CSD"],
      "semesters": ["Sem 5"],
    },
    {
      "name": "Database Management Systems",
      "branches": ["CSD"],
      "semesters": ["Sem 5"],
    },
    {
      "name": "Artificial Intelligence",
      "branches": ["CSD"],
      "semesters": ["Sem 5"],
    },
    {
      "name": "Computer Networks",
      "branches": ["CSD"],
      "semesters": ["Sem 5"],
    },
    {
      "name": "Tools and Practices for Data Science – III",
      "branches": ["CSD"],
      "semesters": ["Sem 5"],
    },
    {
      "name": "Mini Project – I",
      "branches": ["CSD"],
      "semesters": ["Sem 5"],
    },
    // ===================== SEM 6 =====================
    {
      "name": "Computer Vision and Deep Learning",
      "branches": ["CSD"],
      "semesters": ["Sem 6"],
    },
    {
      "name": "Big Data Analytics",
      "branches": ["CSD"],
      "semesters": ["Sem 6"],
    },
    {
      "name": "Data Mining and Warehousing",
      "branches": ["CSD"],
      "semesters": ["Sem 6"],
    },
    {
      "name": "Design Thinking",
      "branches": ["CSD"],
      "semesters": ["Sem 6"],
    },
    {
      "name": "Open Course – I",
      "branches": ["CSD"],
      "semesters": ["Sem 6"],
    },
    {
      "name": "Mini Project – II",
      "branches": ["CSD"],
      "semesters": ["Sem 6"],
    },

  ];

  

  // Step 1: Group by subject name
  Map<String, Map<String, List<String>>> grouped = {};

  for (final s in subjects) {
    final String subjectName = (s['name'] as String)
        .trim()
        .replaceAll("&", "and")
        .replaceAll(RegExp(r'\s+'), ' ');

    final List branches = s['branches'] as List;
    final List semesters = s['semesters'] as List;

    grouped.putIfAbsent(subjectName, () => {});

    for (final branch in branches) {
      grouped[subjectName]!.putIfAbsent(branch, () => []);

      for (final sem in semesters) {
        if (!grouped[subjectName]![branch]!.contains(sem)) {
          grouped[subjectName]![branch]!.add(sem);
        }
      }
    }
  }

  print("🔥 Total Unique Subjects: ${grouped.length}");

  // // Step 2: Clear old collection (IMPORTANT for clean structure)
  // final oldDocs = await firestore.collection('global_pyqs').get();
  // for (final doc in oldDocs.docs) {
  //   await doc.reference.delete();
  // }

  // print("🗑 Old data cleared");

  // Step 3: Store using subject name as document ID
  for (final entry in grouped.entries) {
    final subjectName = entry.key;

    await firestore.collection('global_pyqs').doc(subjectName).set({
      'subject': subjectName,
      'branches': entry.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    print("✅ Added: $subjectName");
  }

  print("🎉 Subjects seeded successfully");
} 