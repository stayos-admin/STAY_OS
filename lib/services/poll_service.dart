import 'package:cloud_firestore/cloud_firestore.dart';

class PollService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get currentPoll =>
      _db.collection("active_poll").doc("current");

  CollectionReference<Map<String, dynamic>> get optionsRef =>
      currentPoll.collection("options");

  /// ================= GET POLL =================

  Future<DocumentSnapshot<Map<String, dynamic>>> getPoll() async {
    return await currentPoll.get();
  }

  /// ================= STREAM OPTIONS =================

  Stream<QuerySnapshot<Map<String, dynamic>>> getOptionsStream() {
    return optionsRef.orderBy("hour24").snapshots();
  }

  /// ================= WHATSAPP STYLE VOTE =================
  /// Uses approved_users.pollVote

  Future<void> vote({
    required String optionId,
    required String userMobile,
  }) async {

    final userRef =
        _db.collection("approved_users").doc(userMobile);

    final userSnap = await userRef.get();

    if (!userSnap.exists) return;

    final previousVote = userSnap.data()?['pollVote'];

    /// 🔥 If same option tapped → do nothing
    if (previousVote == optionId) {
      return;
    }

    /// 🔥 Remove previous vote if exists
    if (previousVote != null) {
      await optionsRef.doc(previousVote).update({
        "voteCount": FieldValue.increment(-1),
      });
    }

    /// 🔥 Add new vote
    await optionsRef.doc(optionId).update({
      "voteCount": FieldValue.increment(1),
    });

    /// 🔥 Update user document
    await userRef.update({
      "pollVote": optionId,
      "pollVoteTime": FieldValue.serverTimestamp(),
    });
  }

  /// ================= CREATE POLL =================

  Future<void> createPoll(
    String question,
    List<String> options,
  ) async {

    await currentPoll.set({
      "question": question,
      "isActive": true,
      "createdAt": FieldValue.serverTimestamp(),
    });

    /// Delete old options
    final oldOptions = await optionsRef.get();
    for (var doc in oldOptions.docs) {
      await doc.reference.delete();
    }

    /// Add new options
    for (int i = 0; i < options.length; i++) {
      await optionsRef.add({
        "text": options[i],
        "voteCount": 0,
        "hour24": i,
      });
    }

    /// Reset pollVote of all users
    final usersSnapshot =
        await _db.collection("approved_users").get();

    for (var user in usersSnapshot.docs) {
      await user.reference.update({
        "pollVote": null,
      });
    }
  }

  /// ================= RESET AT 6PM =================

  Future<void> resetPoll() async {

    final options = await optionsRef.get();

    for (var doc in options.docs) {
      await doc.reference.update({
        "voteCount": 0,
      });
    }

    final users =
        await _db.collection("approved_users").get();

    for (var user in users.docs) {
      await user.reference.update({
        "pollVote": null,
      });
    }
  }
}