import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../providers/poll_provider.dart';
import '../../services/auth_service.dart';
import '../poll/poll_result_screen.dart';
import '../poll/create_poll_screen.dart';

class PollScreen extends StatefulWidget {
  const PollScreen({super.key});

  @override
  State<PollScreen> createState() => _PollScreenState();
}

class _PollScreenState extends State<PollScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PollProvider>(context);
    final userMobile = AuthService.currentUser?['mobile'] ?? "";
    final role = AuthService.currentRole;
    final isAdmin = role == "admin" || role == "warden";

    if (provider.isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xffEDEDED),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xffEDEDED),
      
      /// 🔵 UPDATED APP BAR
      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),
        foregroundColor: Colors.white, // ⬅️ This makes the back arrow white
        title: const Text(
          "Today's Poll",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: false, // ⬅️ This aligns the text to the left
        elevation: 0,
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.add_circle),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreatePollScreen()),
                );
              },
            ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xffF4F4F4),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                provider.question.isEmpty 
                    ? "No active poll currently." 
                    : provider.question,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff0F2854),
                ),
              ),

              const SizedBox(height: 20),

              /// OPTIONS LIST
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: provider.optionsStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();

                  final options = snapshot.data!.docs;
                  int totalVotes = 0;
                  for (var doc in options) {
                    totalVotes += (doc.data()['voteCount'] ?? 0) as int;
                  }

                  return StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("approved_users")
                        .doc(userMobile)
                        .snapshots(),
                    builder: (context, userSnap) {
                      final userData = userSnap.data?.data() as Map<String, dynamic>?;
                      final myVote = userData?['pollVote'];

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(), 
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                          final doc = options[index];
                          final data = doc.data();
                          final voteCount = (data['voteCount'] ?? 0) as int;
                          final percent = totalVotes == 0 ? 0.0 : voteCount / totalVotes;
                          final isSelected = myVote == doc.id;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () async {
                                          if (userMobile.isNotEmpty) {
                                            await provider.vote(doc.id, userMobile);
                                          }
                                        },
                                        child: Row(
                                          children: [
                                            Icon(
                                              isSelected 
                                                  ? Icons.check_circle 
                                                  : Icons.radio_button_unchecked,
                                              color: isSelected 
                                                  ? const Color(0xff2F5EA8) 
                                                  : Colors.grey,
                                              size: 22,
                                            ),
                                            const SizedBox(width: 12),
                                            Flexible(
                                              child: Text(
                                                data['text'] ?? "",
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: isSelected 
                                                      ? FontWeight.bold 
                                                      : FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Text(
                                      "$voteCount",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: percent),
                                  duration: const Duration(milliseconds: 500),
                                  builder: (context, value, child) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: LinearProgressIndicator(
                                        value: value,
                                        minHeight: 10,
                                        backgroundColor: const Color(0xffE0E0E0),
                                        color: isSelected 
                                            ? const Color(0xff2F5EA8) 
                                            : const Color(0xff94A3B8),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 10),

              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PollResultScreen()),
                    );
                  },
                  icon: const Icon(Icons.bar_chart, color: Color(0xff2F5EA8)),
                  label: const Text(
                    "View detailed results",
                    style: TextStyle(
                      color: Color(0xff2F5EA8),
                      fontSize: 15,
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