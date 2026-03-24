import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../providers/poll_provider.dart';
import '../../services/auth_service.dart';
import 'poll_result_screen.dart';
import 'create_poll_screen.dart';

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
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      color: const Color(0xffEDEDED),
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xffF4F4F4),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// TITLE ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                const Text(
                  "Today's Poll",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                if (isAdmin)
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle,
                      color: Color(0xff2F5EA8),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreatePollScreen(),
                        ),
                      );
                    },
                  ),
              ],
            ),

            const SizedBox(height: 18),

            Text(
              provider.question,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 20),

            /// OPTIONS
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: provider.optionsStream,
                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const SizedBox();
                  }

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

                      final userData =
                          userSnap.data?.data() as Map<String, dynamic>?;

                      final myVote = userData?['pollVote'];

                      return ListView(
                        children: options.map((doc) {

                          final data = doc.data();
                          final voteCount =
                              (data['voteCount'] ?? 0) as int;

                          final percent = totalVotes == 0
                              ? 0.0
                              : voteCount / totalVotes;

                          final isSelected = myVote == doc.id;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [

                                    Row(
                                      children: [

                                        GestureDetector(
                                          onTap: () async {
                                            if (userMobile.isEmpty) return;

                                            await provider.vote(
                                                doc.id,
                                                userMobile);
                                          },
                                          child: Container(
                                            width: 22,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: isSelected
                                                    ? const Color(0xff2F5EA8)
                                                    : Colors.grey,
                                                width: 2,
                                              ),
                                            ),
                                            child: isSelected
                                                ? const Center(
                                                    child: Icon(
                                                      Icons.circle,
                                                      size: 12,
                                                      color: Color(0xff2F5EA8),
                                                    ),
                                                  )
                                                : null,
                                          ),
                                        ),

                                        const SizedBox(width: 12),

                                        Text(
                                          data['text'],
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),

                                    Text(
                                      voteCount.toString(),
                                      style: const TextStyle(
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                /// SMOOTH PROGRESS BAR
                                TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: percent),
                                  duration:
                                      const Duration(milliseconds: 300),
                                  builder:
                                      (context, value, child) {
                                    return LinearProgressIndicator(
                                      value: value,
                                      minHeight: 8,
                                      backgroundColor:
                                          const Color(0xffE0E0E0),
                                      color:
                                          const Color(0xff2F5EA8),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PollResultScreen(),
                    ),
                  );
                },
                child: const Text(
                  "View results",
                  style: TextStyle(
                    color: Color(0xff2F5EA8),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}