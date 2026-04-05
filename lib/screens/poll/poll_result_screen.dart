import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PollResultScreen extends StatelessWidget {
  const PollResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pollRef = FirebaseFirestore.instance.collection("active_poll").doc("current");

    return Scaffold(
      backgroundColor: const Color(0xffEDEDED),
      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),
        foregroundColor: Colors.white,
        centerTitle: false,
        elevation: 0,
        title: const Text("Poll results", style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: pollRef.snapshots(),
        builder: (context, pollSnap) {
          if (!pollSnap.hasData || !pollSnap.data!.exists) {
            return const Center(child: Text("No active poll."));
          }

          final question = pollSnap.data!['question'];

          return StreamBuilder<QuerySnapshot>(
            stream: pollRef.collection("options").orderBy("hour24").snapshots(),
            builder: (context, optionSnap) {
              if (!optionSnap.hasData) return const Center(child: CircularProgressIndicator());

              final optionsDocs = optionSnap.data!.docs;
              final List<String> currentOptionIds = optionsDocs.map((doc) => doc.id).toList();

              return StreamBuilder<QuerySnapshot>(
                // FETCH NAMES: From approved_users
                stream: FirebaseFirestore.instance
                    .collection("approved_users")
                    .where("pollVote", isNull: false)
                    .snapshots(),
                builder: (context, userSnap) {
                  if (!userSnap.hasData) return const Center(child: CircularProgressIndicator());

                  final activeVoters = userSnap.data!.docs.where((u) {
                    return currentOptionIds.contains(u['pollVote']);
                  }).toList();

                  int totalVotes = activeVoters.length;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(question, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text("$totalVotes members voted", style: const TextStyle(color: Colors.black54, fontSize: 14)),
                          const SizedBox(height: 20),

                          ...optionsDocs.map((option) {
                            final optionId = option.id;
                            final text = option['text'];
                            
                            // Filter users for this specific option
                            final votersForThisOption = activeVoters.where((u) => u['pollVote'] == optionId).toList();

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xff0F2854))),
                                    Text(votersForThisOption.length.toString(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // Loop through voters to show NAMES
                                ...votersForThisOption.map((userDoc) {
                                  final data = userDoc.data() as Map<String, dynamic>;
                                  final name = data['name'] ?? "Unknown";
                                  final time = data['pollVoteTime'];

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor: const Color(0xffE8ECF4),
                                          child: Text(name.isNotEmpty ? name[0].toUpperCase() : "?", style: const TextStyle(fontSize: 12)),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(child: Text(name, style: const TextStyle(fontSize: 14))),
                                        Text(
                                          time == null ? "" : DateFormat.Hm().format(time.toDate()),
                                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                                const Divider(height: 30),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}