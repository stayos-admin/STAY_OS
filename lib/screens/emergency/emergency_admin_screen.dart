import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class EmergencyAdminScreen extends StatefulWidget {
  const EmergencyAdminScreen({super.key});

  @override
  State<EmergencyAdminScreen> createState() => _EmergencyAdminScreenState();
}

class _EmergencyAdminScreenState extends State<EmergencyAdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final primary = const Color(0xff0F2854);
  final accent = const Color(0xff2F5EA8);
  final background = const Color(0xffF8FAFD);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Status bar icons (battery, towers) set to white
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light, 
      statusBarBrightness: Brightness.dark, 
    ));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// ADD CONTACT DIALOG
  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          "New Emergency Contact",
          style: TextStyle(color: primary, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                  labelText: "Service Name (e.g. Ambulance)"),
            ),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "Phone Number"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              shape: const StadiumBorder(),
            ),
            onPressed: () async {
              if (nameController.text.isNotEmpty &&
                  phoneController.text.isNotEmpty) {
                await FirebaseFirestore.instance
                    .collection("emergency_contacts")
                    .add({
                  "name": nameController.text.trim(),
                  "phone": phoneController.text.trim(),
                });
                if (mounted) Navigator.pop(context);
              }
            },
            child: const Text(
              "Add",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  /// DELETE CONTACT DIALOG
  void _confirmDeleteContact(String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Remove Contact?"),
        content: Text("Delete $name from emergency contacts?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Keep")),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection("emergency_contacts")
                  .doc(id)
                  .delete();
              if (mounted) Navigator.pop(context);
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// CONFIRM DISMISS ALERT
  void _confirmDismissAlert(String docId, String studentName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Clear Alert?"),
        content: Text("Are you sure you want to dismiss the alert from $studentName?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection("emergency_requests")
                  .doc(docId)
                  .delete();
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Alert from $studentName dismissed")),
                );
              }
            },
            child: const Text("Dismiss", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70), 
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: primary,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Emergency Hub",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Material(
            color: Colors.white,
            elevation: 1, 
            child: TabBar(
              controller: _tabController,
              labelColor: primary, 
              unselectedLabelColor: Colors.grey, 
              indicatorColor: primary, 
              indicatorWeight: 3,
              tabs: const [
                Tab(text: "Active Alerts"),
                Tab(text: "Contacts"),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRequestsTab(),
                _buildContactsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsTab() {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        backgroundColor: primary,
        onPressed: _showAddContactDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("emergency_contacts")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.03), blurRadius: 15)
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.red.shade50,
                    child: const Icon(Icons.local_hospital, color: Colors.red),
                  ),
                  title: Text(
                    data['name'] ?? "No Name",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(data['phone'] ?? ""),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () =>
                        _confirmDeleteContact(docs[i].id, data['name']),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildRequestsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("emergency_requests")
          .orderBy("timestamp", descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final requests = snapshot.data!.docs;

        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 64, color: Colors.green.shade200),
                const SizedBox(height: 16),
                const Text("All clear. No pending requests.", style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: requests.length,
          itemBuilder: (context, i) {
            final req = requests[i].data() as Map<String, dynamic>;
            final bool isCritical = req['type'] == "critical";
            final String studentName = req['name'] ?? "Unknown";
            final DateTime? date = (req['timestamp'] as Timestamp?)?.toDate();
            final formattedDate = date != null ? DateFormat('hh:mm a • dd MMM').format(date) : "N/A";

            return Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20)
                ],
                border: Border.all(
                  color: isCritical ? Colors.red.withOpacity(0.3) : Colors.orange.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isCritical ? Colors.red.shade50 : Colors.orange.shade50,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
                    ),
                    child: Row(
                      children: [
                        Icon(isCritical ? Icons.report_problem : Icons.medical_services, size: 18, color: isCritical ? Colors.red : Colors.orange.shade800),
                        const SizedBox(width: 8),
                        Text(
                          isCritical ? "CRITICAL ALERT" : "HELP REQUESTED",
                          style: TextStyle(fontWeight: FontWeight.w900, color: isCritical ? Colors.red : Colors.orange.shade800, fontSize: 12),
                        ),
                        const Spacer(),
                        Text(formattedDate, style: const TextStyle(fontSize: 11, color: Colors.blueGrey, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _infoTile(Icons.person, "Student", studentName),
                        _infoTile(Icons.meeting_room, "Room No", req['room']),
                        _infoTile(Icons.smartphone, "Mobile", req['userMobile']),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: background,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _confirmDismissAlert(requests[i].id, studentName),
                        child: const Text("Dismiss Request", style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _infoTile(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: 16, color: accent),
          ),
          const SizedBox(width: 12),
          Text("$label: ", style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Expanded(child: Text(value ?? "N/A", style: TextStyle(color: primary, fontWeight: FontWeight.bold, fontSize: 14))),
        ],
      ),
    );
  }
}