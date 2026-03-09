import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/poll_service.dart';

class PollProvider extends ChangeNotifier {
  final PollService _service = PollService();

  String question = "";
  bool isLoading = true;

  PollProvider() {
    loadPoll();
    scheduleDailyReset();
  }

  Future<void> loadPoll() async {
    final doc = await _service.getPoll();

    if (doc.exists) {
      question = doc.data()?['question'] ?? "";
    }

    isLoading = false;
    notifyListeners();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> get optionsStream =>
      _service.getOptionsStream();

  Future<void> vote(
  String optionId,
  String mobile,
) async {
  await _service.vote(
    optionId: optionId,
    userMobile: mobile,
  );
}

  void scheduleDailyReset() {
    final now = DateTime.now();
    final sixPM = DateTime(now.year, now.month, now.day, 18);

    Duration duration;

    if (now.isAfter(sixPM)) {
      duration =
          sixPM.add(const Duration(days: 1)).difference(now);
    } else {
      duration = sixPM.difference(now);
    }

    Timer(duration, () async {
      await _service.resetPoll();
      scheduleDailyReset();
    });
  }
}