import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/poll_service.dart';

class PollProvider extends ChangeNotifier {
  final PollService _service = PollService();

  String question = "No active poll";
  bool isLoading = true;
  Timer? _resetTimer;

  PollProvider() {
    loadPoll();
    scheduleDailyReset();
  }

  Future<void> loadPoll() async {
    try {
      final doc = await _service.getPoll();
      if (doc.exists) {
        question = doc.data()?['question'] ?? "No active poll";
      } else {
        question = "No active poll";
      }
    } catch (e) {
      question = "No active poll";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> get optionsStream =>
      _service.getOptionsStream();

  Future<void> vote(String optionId, String mobile) async {
    await _service.vote(
      optionId: optionId,
      userMobile: mobile,
    );
  }

  void scheduleDailyReset() {
    _resetTimer?.cancel();
    final now = DateTime.now();
    
    // Set target to 18:09 (6:09 PM)
    var scheduledTime = DateTime(now.year, now.month, now.day, 18, 9);

    // If it's already past 18:09, schedule for tomorrow
    if (now.isAfter(scheduledTime)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    final duration = scheduledTime.difference(now);

    _resetTimer = Timer(duration, () async {
      await _service.resetPoll();
      question = "No active poll";
      notifyListeners();
      scheduleDailyReset(); // Re-schedule for next day
    });
  }

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }
}