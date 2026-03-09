import 'package:flutter/material.dart';
import '../auth/login_screen.dart';
import '../students/students_screen.dart';
import '../pyqs/select_branch_screen.dart';
import '../pyqs/pyq_approval_screen.dart';
import '../../services/auth_service.dart';
import '../exit/exit_pass_screen.dart';
import '../washing/washing_screen.dart';
import '../contacts/contacts_screen.dart';
import '../complaints/complaints_screen.dart';
import '../poll/poll_screen.dart';
import '../payments/payment_screen.dart';
import '../menu/menu_screen.dart';
import '../emergency/emergency_screen.dart';
import '../profile/profile_screen.dart';
import '../pyqs/add_subject_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Determine screen type
    final double width = MediaQuery.of(context).size.width;
    final bool isDesktop = width > 900;

    return Scaffold(
      drawer: const CustomDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xff0F2854),
        elevation: 0,
        centerTitle: isDesktop,
        title: const Text(
          "StayOS",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      // Use Center + ConstrainedBox to prevent content from stretching too wide on Web
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: IndexedStack(
            index: currentIndex,
            children: [
              _homeBody(context),
              const PollScreen(),
              const MenuScreen(),
              const SelectBranchScreen(),
            ],
          ),
        ),
      ),
      // Hide BottomNav on wide screens if preferred, or keep it for consistency
      bottomNavigationBar: isDesktop 
          ? null 
          : BottomNavigationBar(
              currentIndex: currentIndex,
              selectedItemColor: const Color(0xff0F2854),
              unselectedItemColor: Colors.grey,
              type: BottomNavigationBarType.fixed,
              onTap: (i) => setState(() => currentIndex = i),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
                BottomNavigationBarItem(icon: Icon(Icons.poll), label: "Poll"),
                BottomNavigationBarItem(icon: Icon(Icons.restaurant), label: "Food"),
                BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: "PYQs"),
              ],
            ),
    );
  }

  Widget _homeBody(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    // Responsive grid column logic
    int crossAxisCount = 2;
    if (screenWidth > 1100) {
      crossAxisCount = 4;
    } else if (screenWidth > 700) {
      crossAxisCount = 3;
    }

    return CustomScrollView(
      slivers: [
        // FIXED: Explicitly named 'sliver' parameter to avoid error
        SliverPadding(
          padding: const EdgeInsets.all(24),
          sliver: SliverToBoxAdapter(
            child: Text(
              "Services",
              style: TextStyle(
                fontSize: screenWidth > 600 ? 28 : 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              childAspectRatio: screenWidth > 900 ? 1.3 : 0.95,
            ),
            delegate: SliverChildListDelegate([
              ServiceCard(
                icon: Icons.groups,
                title: "Students",
                subtitle: "Floor-wise directory",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentsScreen())),
              ),
              ServiceCard(
                icon: Icons.credit_card,
                title: "Payments",
                subtitle: "Fees & dues",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentScreen())),
              ),
              ServiceCard(
                icon: Icons.exit_to_app,
                title: "Exit Pass",
                subtitle: "Request hostel exit",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExitPassScreen())),
              ),
              ServiceCard(
                icon: Icons.contacts,
                title: "Contacts",
                subtitle: "Important numbers",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ContactsScreen())),
              ),
              ServiceCard(
                icon: Icons.local_laundry_service,
                title: "Washing",
                subtitle: "Book time slot",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WashingScreen())),
              ),
              const ServiceCard(
                icon: Icons.sports_cricket,
                title: "Sports",
                subtitle: "Ground booking",
              ),
              ServiceCard(
                icon: Icons.report_problem,
                title: "Complaint",
                subtitle: "Raise an issue",
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ComplaintsScreen())),
              ),
              EmergencyCard(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyScreen())),
              ),
            ]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }
}

class ServiceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const ServiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffE8F0FA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xffAFC4E8), width: 1.4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 28, color: const Color(0xff0F2854)),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xff0F2854),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 13, color: Color(0xff5C6F91)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class EmergencyCard extends StatelessWidget {
  final VoidCallback? onTap;
  const EmergencyCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffD32F2F),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Icon(Icons.local_hospital, size: 28, color: Colors.white),
            Spacer(),
            Text(
              "Emergency",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Immediate help",
              style: TextStyle(fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final name = user?['name'] ?? "User";
    final mobile = user?['mobile'] ?? "";
    final room = user?['room'] ?? "";

    return Drawer(
      child: Column(
        children: [
          Container(
            height: 240,
            width: double.infinity,
            color: const Color(0xff0F2854),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 48, color: Color(0xff0F2854)),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(mobile, style: const TextStyle(color: Colors.white70)),
                Text(
                  "Room $room",
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Profile"),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          if (AuthService.currentRole == "pyqHandler") ...[
            ListTile(
              leading: const Icon(Icons.verified),
              title: const Text("PYQ Approval"),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PyqApprovalScreen())),
            ),
            ListTile(
              leading: const Icon(Icons.add_box),
              title: const Text("Add Subject"),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddSubjectScreen())),
            ),
          ],
          const ListTile(leading: Icon(Icons.info), title: Text("About Us")),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () async {
              await AuthService.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}