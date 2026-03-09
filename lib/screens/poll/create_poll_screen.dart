import 'package:flutter/material.dart';
import '../../services/poll_service.dart';
import '../../services/onesignal_services.dart';

class CreatePollScreen extends StatefulWidget {
  const CreatePollScreen({super.key});

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  final TextEditingController questionController = TextEditingController();

  // Start with two default options
  final List<TextEditingController> options = [
    TextEditingController(),
    TextEditingController(),
  ];

  final PollService _service = PollService();
  bool isLoading = false;

  Future<void> _createPoll() async {
    // 1. Validation: Ensure question and at least 2 options are filled
    if (questionController.text.isEmpty ||
            options.any((controller) => controller.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in the question and all options")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // 2. Save the poll to Firestore
      await _service.createPoll(
        questionController.text.trim(),
        options.map((e) => e.text.trim()).toList(),
      );

      // 3. Trigger OneSignal Notification to all students
      await OneSignalService.sendToRoles(
        roles: ['student'],
        title: '🗳️ New Poll: ${questionController.text.trim()}',
        message: 'A new poll is live! Tap here to cast your vote.',
        data: {'type': 'poll'},
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Poll created and students notified!")),
        );
      }
    } catch (e) {
      debugPrint("Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to create poll: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _addOption() {
    setState(() {
      options.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    if (options.length > 2) {
      setState(() {
        options[index].dispose();
        options.removeAt(index);
      });
    }
  }

  @override
  void dispose() {
    questionController.dispose();
    for (var controller in options) {
      controller.dispose();
    }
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
              const Text(
                "Question",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: questionController,
                decoration: InputDecoration(
                  hintText: "Enter poll question...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Options",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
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
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      if (options.length > 2)
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: Colors.red),
                          onPressed: () => _removeOption(index),
                        ),
                    ],
                  ),
                );
              }),
              TextButton.icon(
                onPressed: _addOption,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text("Add Another Option"),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff0F2854),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isLoading ? null : _createPoll,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Create & Send Notification",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}