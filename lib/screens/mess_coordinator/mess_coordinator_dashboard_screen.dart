import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../students/students_screen.dart';
import '../contacts/contacts_screen.dart';
import '../exit/exit_pass_screen.dart';
import '../auth/login_screen.dart';
import '../poll/poll_screen.dart';
import 'menu_coordinator_screen.dart';

class MessCoordinatorDashboardScreen extends StatelessWidget {
  const MessCoordinatorDashboardScreen({super.key});

  static const Color primary = Color(0xff0F2854);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        title: const Text(
          "Mess Coordinator Dashboard",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),

        // 🔴 Logout Button
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await AuthService.logout();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Management Services",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.95,
                children: [

                  /// STUDENTS
                  _DashboardCard(
                    icon: Icons.groups,
                    title: "Students",
                    subtitle: "View directory",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudentsScreen(),
                        ),
                      );
                    },
                  ),

                  /// CONTACTS
                  _DashboardCard(
                    icon: Icons.contacts,
                    title: "Contacts",
                    subtitle: "Add / Delete",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ContactsScreen(),
                        ),
                      );
                    },
                  ),

                  /// POLL
                  _DashboardCard(
                    icon: Icons.poll,
                    title: "Poll",
                    subtitle: "Create poll",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PollScreen(),
                        ),
                      );
                    },
                  ),

                  // / EXIT PASS
                  _DashboardCard(
                    icon: Icons.exit_to_app,
                    title: "Exit Pass",
                    subtitle: "Approve requests",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ExitPassScreen(),
                        ),
                      );
                    },
                  ),

                  /// ⭐ MENU (NEW)
                  _DashboardCard(
                    icon: Icons.restaurant_menu,
                    title: "Menu",
                    subtitle: "Manage mess menu",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MenuCoordinatorScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  static const Color primary = Color(0xff0F2854);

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
            Icon(icon, size: 28, color: primary),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}