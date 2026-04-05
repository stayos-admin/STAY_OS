import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/poll_service.dart';
import '../../services/onesignal_services.dart';

class CreatePollScreen extends StatefulWidget {
  const CreatePollScreen({super.key});

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final TextEditingController questionController = TextEditingController();
  final List<TextEditingController> options = [TextEditingController(), TextEditingController()];
  final PollService _service = PollService();
  bool isLoading = false;

  // Added: Reset logic for names
  Future<void> _resetAllUserVotes() async {
    final usersCollection = FirebaseFirestore.instance.collection("approved_users");
    final snapshot = await usersCollection.where("pollVote", isNull: false).get();
    if (snapshot.docs.isEmpty) return;
    WriteBatch batch = FirebaseFirestore.instance.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'pollVote': null, 'pollVoteTime': null});
    }
    await batch.commit();
  }

  Future<void> _createPoll() async {
    if (questionController.text.trim().isEmpty || options.any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    setState(() => isLoading = true);
    try {
      await _resetAllUserVotes(); // Clear old names/votes
      await _service.createPoll(questionController.text.trim(), options.map((e) => e.text.trim()).toList());
      await OneSignalService.sendToRoles(
        roles: ['student'],
        title: '🗳️ New Poll: ${questionController.text.trim()}',
        message: 'Tap to vote!',
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ... (Your existing _addOption, _removeOption, and build methods remain exactly the same)
  // Just ensure _createPoll is called on your ElevatedButton
  
  @override
  void dispose() {
    questionController.dispose();
    for (var c in options) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create New Poll"),
        backgroundColor: const Color(0xff0F2854),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Question", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              TextField(
                controller: questionController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: "e.g., Are you coming for dinner today?",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 24),
              const Text("Options", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...options.asMap().entries.map((entry) {
                int index = entry.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: entry.value,
                          decoration: InputDecoration(
                            labelText: "Option ${index + 1}",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      if (options.length > 2)
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: Colors.red),
                          onPressed: () { setState(() { options.removeAt(index); }); },
                        ),
                    ],
                  ),
                );
              }),
              TextButton.icon(
                onPressed: () { setState(() { options.add(TextEditingController()); }); },
                icon: const Icon(Icons.add_circle_outline),
                label: const Text("Add Another Option"),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity, height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff0F2854), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: isLoading ? null : _createPoll,
                  child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Create & Send Notification", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}