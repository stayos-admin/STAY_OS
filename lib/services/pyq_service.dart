import 'package:cloud_firestore/cloud_firestore.dart';

class PyqService {
  static final _db = FirebaseFirestore.instance;

  /// Get subjects by branch + semester
  static Stream<List<Map<String, dynamic>>> getSubjects({
    required String branch,
    required String semester,
  }) {
    return _db.collection('global_pyqs').snapshots().map((snap) {
      return snap.docs.where((doc) {
        final data = doc.data();
        if (!data.containsKey('branches')) return false;
        if (!data['branches'].containsKey(branch)) return false;

        final semList = List<String>.from(data['branches'][branch]);
        return semList.contains(semester);
      }).map((doc) => {
            'id': doc.id,
            'subject': doc['subject'],
          }).toList();
    });
  }
}
