import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../students/students_screen.dart';
import '../contacts/contacts_screen.dart';
import '../exit/exit_pass_screen.dart';
import '../auth/login_screen.dart';
import 'accountant_dashboard_payment_screen.dart';
import 'accountant_approval_screen.dart'; // Added for Approval Screen navigation
import '../warden/admin_poll_screen.dart';
import '../emergency/emergency_admin_screen.dart';
import '../warden/warden_exit_manager_screen.dart';
import '../warden/admin_poll_screen.dart';

class AccountantDashboardScreen extends StatelessWidget {
  const AccountantDashboardScreen({super.key});

  static const Color primary = Color(0xff0F2854);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        title: const Text(
          "Accountant Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),

        // 🔴 Logout Button Top Right
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await AuthService.logout();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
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

                  // ─── STUDENT APPROVAL CARD (NEWLY ADDED) ───
                  _DashboardCard(
                    icon: Icons.how_to_reg_rounded,
                    title: "Approval",
                    subtitle: "Verify Entry",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AccountantApprovalScreen(),
                        ),
                      );
                    },
                  ),
                  
                  _DashboardCard(
                    icon: Icons.account_balance_wallet,
                    title: "Payments",
                    subtitle: "Approve",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AccountantDashboardPaymentScreen(),
                        ),
                      );
                    },
                  ),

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
                  _DashboardCard(
                    icon: Icons.emergency_share,
                    title: "Emergency",
                    subtitle: "Alerts & Contacts",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EmergencyAdminScreen(),
                        ),
                      );
                    },
                  ),
                  _DashboardCard(
                    icon: Icons.poll,
                    title: "Poll",
                    subtitle: "Create poll",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PollScreen()),
                      );
                    },
                  ),

                  _DashboardCard(
                    icon: Icons.exit_to_app,
                    title: "Exit Pass",
                    subtitle: "Approve requests",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WardenExitManagerScreen(),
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
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}