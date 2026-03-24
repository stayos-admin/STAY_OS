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
  final Color primaryBlue = const Color(0xff0F2854);
  final Color accentBlue = const Color(0xff3D63FF);
  final Color bgLight = const Color(0xffF8FAFC);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PollProvider>(context);
    final userMobile = AuthService.currentUser?['mobile'] ?? "";
    final role = AuthService.currentRole;
    final isAdmin = role == "admin" || role == "warden";

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xff0F2854)));
    }

    return Scaffold(
      backgroundColor: bgLight,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ── HEADER SECTION ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("HOSTEL OPINION", 
                      style: TextStyle(color: accentBlue, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.2)),
                    const Text("Today's Poll", 
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xff0F2854))),
                  ],
                ),
                if (isAdmin)
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePollScreen())),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: primaryBlue, shape: BoxShape.circle),
                      child: const Icon(Icons.add, color: Colors.white, size: 24),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 25),

            /// ── POLL CARD ──
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question Icon & Text
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.help_outline_rounded, color: accentBlue, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          provider.question,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xff1E293B), height: 1.4),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  /// ── OPTIONS STREAM ──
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
                        stream: FirebaseFirestore.instance.collection("approved_users").doc(userMobile).snapshots(),
                        builder: (context, userSnap) {
                          final userData = userSnap.data?.data() as Map<String, dynamic>?;
                          final myVote = userData?['pollVote'];

                          return Column(
                            children: options.map((doc) {
                              final data = doc.data();
                              final voteCount = (data['voteCount'] ?? 0) as int;
                              final percent = totalVotes == 0 ? 0.0 : voteCount / totalVotes;
                              final isSelected = myVote == doc.id;

                              return _buildOptionRow(
                                text: data['text'],
                                percent: percent,
                                voteCount: voteCount,
                                isSelected: isSelected,
                                onTap: () async {
                                  if (userMobile.isEmpty) return;
                                  await provider.vote(doc.id, userMobile);
                                },
                              );
                            }).toList(),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 10),
                  
                  // Footer Info
                  Center(
                    child: TextButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PollResultScreen())),
                      icon: Icon(Icons.bar_chart_rounded, color: accentBlue, size: 18),
                      label: Text("View detailed results", 
                        style: TextStyle(color: accentBlue, fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            _buildSafetyNote(),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionRow({
    required String text,
    required double percent,
    required int voteCount,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected ? accentBlue.withOpacity(0.08) : bgLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? accentBlue : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  // Circular Indicator
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? accentBlue : Colors.grey.shade400, width: 2),
                      color: isSelected ? accentBlue : Colors.transparent,
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 12) : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(text, 
                      style: TextStyle(
                        fontSize: 15, 
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? primaryBlue : Colors.black87
                      )),
                  ),
                  Text("${(percent * 100).toInt()}%", 
                    style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? accentBlue : Colors.black54)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: percent),
                duration: const Duration(milliseconds: 600),
                builder: (context, value, child) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 6,
                    backgroundColor: Colors.grey.shade200,
                    color: isSelected ? accentBlue : Colors.grey.shade400,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, color: Colors.amber, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Your votes are anonymous. The warden can only see total counts.",
              style: TextStyle(fontSize: 12, color: Colors.amber.shade900, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}