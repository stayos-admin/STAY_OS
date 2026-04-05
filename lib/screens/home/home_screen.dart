import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart'; // Ensure this is imported
import '../../services/auth_service.dart';

// Screens
import '../sports/sports_screen.dart';
import '../auth/login_screen.dart';
import '../students/students_screen.dart';
import '../pyqs/select_branch_screen.dart';
import '../pyqs/pyq_approval_screen.dart';
import '../exit/exit_pass_screen.dart';
import '../washing/washing_screen.dart';
import '../contacts/contacts_screen.dart';
import '../complaints/complaints_screen.dart';
import '../poll/poll_screen.dart';
import '../payments/payment_screen.dart';
import '../menu/menu_screen.dart';
import '../emergency/emergency_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;
  DateTime selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isDesktop = width > 900;
    final userMobile = AuthService.currentUser?['mobile'] ?? "";

    return Scaffold(
      backgroundColor: const Color(0xffF1F5F9),
      drawer: const CustomDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),
        elevation: 0,
        centerTitle: isDesktop,
        title: const Text("StayOS",
            style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.notes_rounded, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("exit_passes")
            .where("studentMobile", isEqualTo: userMobile)
            .where("status", whereIn: ["out", "pending_out", "pending_in"])
            .snapshots(),
        builder: (context, exitSnap) {
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("complaints")
                .where("studentMobile", isEqualTo: userMobile)
                .where("status", isNotEqualTo: "resolved")
                .snapshots(),
            builder: (context, complaintSnap) {
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("sports_bookings")
                    .where("studentMobile", isEqualTo: userMobile)
                    .snapshots(),
                builder: (context, sportsSnap) {
                  final exitDocs = exitSnap.data?.docs ?? [];
                  final complaintDocs = complaintSnap.data?.docs ?? [];
                  final sportsDocs = sportsSnap.data?.docs ?? [];

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: IndexedStack(
                        index: currentIndex,
                        children: [
                          _homeBody(
                            context,
                            exitDocs.isNotEmpty,
                            exitDocs.isNotEmpty ? exitDocs.first : null,
                            complaintDocs.isNotEmpty,
                            complaintDocs.length,
                            sportsDocs.isNotEmpty,
                            sportsDocs.isNotEmpty ? sportsDocs.first : null,
                          ),
                          const PollScreen(),
                          const MenuScreen(),
                          const SelectBranchScreen(),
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
      bottomNavigationBar: isDesktop ? null : _buildBottomNav(),
    );
  }

  Widget _homeBody(BuildContext context, bool hasExit, DocumentSnapshot? exitDoc,
      bool hasComplaint, int cCount, bool hasSport, DocumentSnapshot? sportDoc) {
    final double screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = screenWidth > 1100 ? 4 : (screenWidth > 700 ? 3 : 2);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildCalendar()),
        if (hasExit || hasComplaint || hasSport)
          SliverToBoxAdapter(
              child: _buildActiveStrip(context, hasExit, exitDoc, hasComplaint,
                  cCount, hasSport, sportDoc)),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(22, 28, 22, 16),
          sliver: SliverToBoxAdapter(
            child: Text("Hostel Services",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff0F172A))),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.0,
            ),
            delegate: SliverChildListDelegate([
              _serviceCard(context, Icons.people_alt_rounded, "Students",
                  "Directory", const Color(0xff6366F1), const Color(0xffEEF2FF),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const StudentsScreen()))),
              _serviceCard(
                  context,
                  Icons.account_balance_wallet_rounded,
                  "Payments",
                  "Fees & Dues",
                  const Color(0xff059669),
                  const Color(0xffD1FAE5),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const PaymentScreen()))),
              _serviceCard(
                  context,
                  Icons.sensor_door_rounded,
                  "Exit Pass",
                  hasExit ? "Active Out" : "Requests",
                  const Color(0xffD97706),
                  const Color(0xffFEF3C7),
                  statusDot: hasExit ? Colors.green : null,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ExitPassScreen()))),
              _serviceCard(context, Icons.support_agent_rounded, "Contacts",
                  "Helpline", const Color(0xff7C3AED), const Color(0xffEDE9FE),
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => ContactsScreen()))),
              _serviceCard(
                  context,
                  Icons.local_laundry_service_rounded,
                  "Washing",
                  "Slot Booking",
                  const Color(0xff0891B2),
                  const Color(0xffCFFAFE),
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const WashingScreen()))),
              _serviceCard(
                  context,
                  Icons.sports_basketball_rounded,
                  "Sports",
                  hasSport ? "Currently Playing" : "Grounds",
                  const Color(0xffDB2777),
                  const Color(0xffFCE7F3),
                  statusDot: hasSport ? Colors.blue : null,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SportsScreen()))),
              _serviceCard(
                  context,
                  Icons.report_problem_rounded,
                  "Complaint",
                  hasComplaint ? "$cCount Active" : "Support",
                  const Color(0xff475569),
                  const Color(0xffF1F5F9),
                  statusDot: hasComplaint ? Colors.amber : null,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ComplaintsScreen()))),
              _buildEmergencyCard(context,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const EmergencyScreen()))),
            ]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }

  Widget _buildActiveStrip(
      BuildContext context,
      bool exit,
      DocumentSnapshot? exitDoc,
      bool complaint,
      int cCount,
      bool sport,
      DocumentSnapshot? sportDoc) {
    return Container(
      color: const Color(0xff0F2854),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
        decoration: const BoxDecoration(
            color: Color(0xffF1F5F9),
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(28), topRight: Radius.circular(28))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Active Right Now",
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff64748B),
                    letterSpacing: 0.8)),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (exit)
                    _statusChip(
                        icon: Icons.sensor_door_rounded,
                        label: "Exit Pass",
                        sublabel: "Active",
                        color: const Color(0xff10B981),
                        bgColor: const Color(0xffF0FDF4),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ExitPassScreen()))),
                  if (exit && (complaint || sport)) const SizedBox(width: 10),
                  if (sport)
                    _statusChip(
                        icon: Icons.sports_basketball_rounded,
                        label: sportDoc?['sportName'] ?? "Sport",
                        sublabel: "Playing",
                        color: Colors.blue,
                        bgColor: const Color(0xffE3F2FD),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SportsScreen()))),
                  if (sport && complaint) const SizedBox(width: 10),
                  if (complaint)
                    _statusChip(
                        icon: Icons.report_problem_rounded,
                        label: "$cCount Open",
                        sublabel: "Complaints",
                        color: const Color(0xffF59E0B),
                        bgColor: const Color(0xffFFFBEB),
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ComplaintsScreen()))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceCard(BuildContext context, IconData icon, String title,
      String desc, Color iconColor, Color bgColor,
      {Color? statusDot, VoidCallback? onTap}) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 16,
                offset: const Offset(0, 6))
          ]),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(14)),
                        child: Icon(icon, color: iconColor, size: 24)),
                    if (statusDot != null)
                      Row(children: [
                        Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                                color: statusDot, shape: BoxShape.circle)),
                        const SizedBox(width: 4),
                        Text("Active",
                            style: TextStyle(
                                color: statusDot,
                                fontSize: 10,
                                fontWeight: FontWeight.w700))
                      ]),
                  ],
                ),
                const Spacer(),
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Color(0xff0F172A))),
                const SizedBox(height: 3),
                Text(desc,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    maxLines: 1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusChip(
      {required IconData icon,
      required String label,
      String? sublabel,
      required Color color,
      required Color bgColor,
      VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.25), width: 1.5)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w800, fontSize: 13)),
              if (sublabel != null)
                Text(sublabel,
                    style: TextStyle(
                        color: color.withOpacity(0.7), fontSize: 11)),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      color: const Color(0xff0F2854),
      padding: const EdgeInsets.only(bottom: 28, left: 20, right: 20, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(DateFormat('MMMM yyyy').format(selectedDate),
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 14),
          SizedBox(
            height: 82,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              itemBuilder: (context, index) {
                DateTime date = DateTime.now().add(Duration(days: index - 3));
                bool isSelected = date.day == selectedDate.day &&
                    date.month == selectedDate.month;
                return GestureDetector(
                  onTap: () => setState(() => selectedDate = date),
                  child: Container(
                    width: 58,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xff3D63FF)
                            : Colors.white.withOpacity(0.09),
                        borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(DateFormat('E').format(date),
                            style: TextStyle(
                                color:
                                    isSelected ? Colors.white70 : Colors.white38,
                                fontSize: 11)),
                        const SizedBox(height: 7),
                        Text(date.day.toString(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: const Color(0xff0F2854),
      unselectedItemColor: Colors.grey.shade400,
      type: BottomNavigationBarType.fixed,
      onTap: (i) => setState(() => currentIndex = i),
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_rounded), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.poll_rounded), label: "Poll"),
        BottomNavigationBarItem(
            icon: Icon(Icons.fastfood_rounded), label: "Menu"),
        BottomNavigationBarItem(
            icon: Icon(Icons.auto_stories_rounded), label: "PYQs"),
      ],
    );
  }

  Widget _buildEmergencyCard(BuildContext context, {required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xffEF4444), Color(0xffB91C1C)]),
          borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: const Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.emergency_rounded, color: Colors.white, size: 24),
              Spacer(),
              Text("Emergency",
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: Colors.white)),
              Text("SOS Help",
                  style: TextStyle(fontSize: 12, color: Colors.white70)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Custom Drawer with Version Display ───
class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            height: 240,
            width: double.infinity,
            decoration: const BoxDecoration(
                color: Color(0xff0F2854),
                borderRadius:
                    BorderRadius.only(bottomRight: Radius.circular(50))),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 48, color: Color(0xff0F2854))),
                const SizedBox(height: 15),
                Text(user?['name'] ?? "User",
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
                Text("${user?['mobile']} • Room ${user?['room']}",
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text("My Profile"),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()))),
          if (AuthService.currentRole == "pyqHandler")
            ListTile(
                leading: const Icon(Icons.verified),
                title: const Text("PYQ Approvals"),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PyqApprovalScreen()))),
          const ListTile(
              leading: Icon(Icons.info_outline), title: Text("About StayOS")),
          
          const Spacer(), // Pushes version and logout to the bottom

          // ─── VERSION DISPLAY ───
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final version = snapshot.data?.version ?? "1.0.0";
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  "StayOS v$version",
                  style: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              );
            },
          ),

          const Divider(indent: 20, endIndent: 20, height: 1),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () async {
              await AuthService.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (r) => false);
              }
            },
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}