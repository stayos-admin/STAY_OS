import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class PollResultScreen extends StatelessWidget {
  const PollResultScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final pollRef = FirebaseFirestore.instance
        .collection("active_poll")
        .doc("current");

    final usersStream = FirebaseFirestore.instance
        .collection("approved_users")
        .where("pollVote", isNotEqualTo: null)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xffEDEDED),
      
      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),
        foregroundColor: Colors.white, // ⬅️ This makes the arrow AND text white
  centerTitle: false,
        elevation: 0,
        title: const Text(
          "Poll results",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: pollRef.snapshots(),
        builder: (context, pollSnap) {

          if (!pollSnap.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final question = pollSnap.data!['question'];

          return StreamBuilder<QuerySnapshot>(
            stream: pollRef
                .collection("options")
                .orderBy("hour24")
                .snapshots(),
            builder: (context, optionSnap) {

              if (!optionSnap.hasData) {
                return const Center(
                    child: CircularProgressIndicator());
              }

              final options = optionSnap.data!.docs;

              return StreamBuilder<QuerySnapshot>(
                stream: usersStream,
                builder: (context, userSnap) {

                  if (!userSnap.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  final users = userSnap.data!.docs;

                  int totalVotes = users.length;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          /// QUESTION
                          Text(
                            question,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            "$totalVotes members voted",
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 20),

                          /// OPTIONS LOOP
                          ...options.map((option) {

                            final optionId = option.id;
                            final text = option['text'];
                            final voteCount =
                                option['voteCount'] ?? 0;

                            /// Filter users who voted this option
                            final voters = users
                                .where((u) =>
                                    u['pollVote'] ==
                                    optionId)
                                .toList();

                            return Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [

                                /// OPTION TITLE
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                  children: [
                                    Text(
                                      text,
                                      style:
                                          const TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                            FontWeight
                                                .w600,
                                      ),
                                    ),
                                    Text(
                                      voteCount
                                          .toString(),
                                      style:
                                          const TextStyle(
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 14),

                                /// VOTERS LIST
                                ...voters.map((user) {

                                  final data =
                                      user.data()
                                          as Map<String,
                                              dynamic>;

                                  final name =
                                      data['name'] ??
                                          "Unknown";

                                  final time =
                                      data[
                                          'pollVoteTime'];

                                  return Padding(
                                    padding:
                                        const EdgeInsets
                                            .only(
                                                bottom:
                                                    14),
                                    child: Row(
                                      children: [

                                        CircleAvatar(
                                          radius: 18,
                                          backgroundColor:
                                              const Color(
                                                  0xffE8ECF4),
                                          child: Text(
                                            name[0]
                                                .toUpperCase(),
                                            style:
                                                const TextStyle(
                                              fontWeight:
                                                  FontWeight
                                                      .w600,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(
                                            width: 12),

                                        Expanded(
                                          child: Text(
                                            name,
                                            style:
                                                const TextStyle(
                                              fontSize:
                                                  15,
                                            ),
                                          ),
                                        ),

                                        Text(
                                          time == null
                                              ? ""
                                              : DateFormat
                                                      .Hm()
                                                  .format(
                                                      time
                                                          .toDate()),
                                          style:
                                              const TextStyle(
                                            color: Colors
                                                .grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),

                                const Divider(
                                  height: 30,
                                ),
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