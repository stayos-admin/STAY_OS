import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/onesignal_services.dart';
import 'gate_pass_history_screen.dart';

class ExitPassScreen extends StatefulWidget {
  const ExitPassScreen({super.key});

  @override
  State<ExitPassScreen> createState() => _ExitPassScreenState();
}

class _ExitPassScreenState extends State<ExitPassScreen> {
  bool isRegular = true;
  String selectedReason = "";
  DateTime? selectedDate;
  bool isLoading = false;
  final TextEditingController customReasonController = TextEditingController();

  final Color primaryBlue = const Color(0xFF142B55);
  final Color lightGrey = const Color(0xFFF4F5F7);

  /// ───────── SEND NOTIFICATION TO GUARD (ONESIGNAL) ─────────
  Future<void> _notifyGuard(String title, String message) async {
    await OneSignalService.sendToRoles(
      roles: ['guard'],
      title: title,
      message: message,
      data: {"type": "exit"},
    );
  }

  /// ───────── CANCEL REQUEST ─────────
  Future<void> _cancelRequest(DocumentReference docRef) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cancel Request?"),
        content: const Text("Are you sure you want to cancel this exit request?"),
        actions: [
          TextButton(
            child: const Text("NO"),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("YES, CANCEL", style: TextStyle(color: Colors.white)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    ) ??
        false;

    if (confirm) {
      await docRef.delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Request cancelled successfully")),
      );
    }
  }

  /// ───────── SUBMIT EXIT ─────────
  Future<void> submitExit() async {
    final user = AuthService.currentUser;

    String reasonText =
        selectedReason == "Custom Reason" ? customReasonController.text.trim() : selectedReason;

    if (!isRegular && (reasonText.isEmpty || selectedDate == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select reason and return date")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection("exit_passes").add({
        "studentName": user?['name'],
        "roomNo": user?['room'],
        "studentMobile": user?['mobile'],
        "reason": isRegular ? "Regular Exit" : reasonText,
        "type": isRegular ? "regular" : "long",
        "status": isRegular ? "out" : "pending_out",
        "exitTime": isRegular ? FieldValue.serverTimestamp() : null,
        "requestTime": FieldValue.serverTimestamp(),
        "entryTime": null,
        "expectedReturnDate": selectedDate?.toIso8601String(),
      });

      /// 🔔 SEND PUSH NOTIFICATION TO GUARD
      await _notifyGuard(
        isRegular ? "Regular Exit" : "Long Exit Request",
        "${user?['name']} requested ${isRegular ? 'regular exit' : 'long exit'}",
      );

      setState(() {
        isLoading = false;
        selectedReason = "";
        selectedDate = null;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return Scaffold(
      backgroundColor: lightGrey,
      appBar: AppBar(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text("Exit Pass", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => const GatePassHistoryScreen())),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("exit_passes")
              .where("studentMobile", isEqualTo: user?['mobile'])
              .where("status", whereIn: ["out", "pending_out", "pending_in"])
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
              var doc = snapshot.data!.docs.first;
              return _buildStatusCard(doc);
            }

            return _buildExitForm();
          },
        ),
      ),
    );
  }

  /// ───────── STATUS CARD ─────────
  Widget _buildStatusCard(DocumentSnapshot doc) {
    String status = doc['status'];
    bool isLong = doc['type'] == "long";

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isLong ? "LONG EXIT" : "REGULAR EXIT",
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12),
                  ),
                  _statusBadge(status),
                ],
              ),
              const SizedBox(height: 25),

              _timelineItem("Request Sent", doc['requestTime'], true),
              _timelineItem("Left Hostel", doc['exitTime'], status == "out" || status == "pending_in"),

              if (status == "pending_in") _timelineItem("Return Requested", Timestamp.now(), true),

              const SizedBox(height: 30),

              if (status == "out")
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: isLong ? Colors.orange : Colors.green,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    onPressed: () async {
                      if (isLong) {
                        await doc.reference.update({"status": "pending_in"});

                        await _notifyGuard(
                          "Return Approval Needed",
                          "${doc['studentName']} is at the gate.",
                        );
                      } else {
                        await doc.reference.update(
                            {"status": "entered", "entryTime": FieldValue.serverTimestamp()});
                      }
                    },
                    child: Text(
                      isLong ? "REQUEST RETURN APPROVAL" : "MARK RETURN",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

              if (status == "pending_out" || status == "pending_in")
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      onPressed: () => _cancelRequest(doc.reference),
                      child: const Text("CANCEL REQUEST",
                          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),

              if (status.contains("pending"))
                const Padding(
                  padding: EdgeInsets.only(top: 15),
                  child: Center(
                    child: Text(
                      "Please wait for Guard approval at the gate",
                      style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _timelineItem(String title, dynamic time, bool completed) {
    return Row(
      children: [
        Column(
          children: [
            Icon(completed ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 18, color: completed ? Colors.green : Colors.grey.shade300),
            Container(width: 2, height: 25, color: Colors.grey.shade100),
          ],
        ),
        const SizedBox(width: 15),
        Text(title,
            style: TextStyle(
                color: completed ? Colors.black : Colors.grey,
                fontWeight: completed ? FontWeight.bold : FontWeight.normal)),
        const Spacer(),
        if (time != null && time is Timestamp)
          Text(DateFormat('hh:mm a').format(time.toDate()),
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  /// ───────── EXIT FORM ─────────
  Widget _buildExitForm() {
    return ListView(
      children: [
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
          child: Row(
            children: [
              _tab("Regular Exit", isRegular, () => setState(() => isRegular = true)),
              _tab("Long Exit", !isRegular, () => setState(() => isRegular = false)),
            ],
          ),
        ),

        const SizedBox(height: 30),

        const Text("Reason", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

        const SizedBox(height: 12),

        Wrap(
          children: isRegular
              ? ["Going to shop", "Going for walk", "Going to Butibori"].map((r) => _chip(r)).toList()
              : ["Going Home", "Going for Trip", "Custom Reason"].map((r) => _chip(r)).toList(),
        ),

        if (selectedReason == "Custom Reason")
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: TextField(
              controller: customReasonController,
              decoration: InputDecoration(
                hintText: "Enter custom reason",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),

        if (!isRegular) ...[
          const SizedBox(height: 25),

          const Text("Expected Return Date", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

          const SizedBox(height: 12),

          GestureDetector(
            onTap: () async {
              DateTime? p = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2035));

              if (p != null) setState(() => selectedDate = p);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(selectedDate == null
                      ? "Select Date"
                      : DateFormat('dd MMM yyyy').format(selectedDate!)),
                  const Icon(Icons.calendar_month, color: Colors.grey),
                ],
              ),
            ),
          ),
        ],

        const SizedBox(height: 40),

        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
            onPressed: isLoading ? null : submitExit,
            child: Text(isRegular ? "SUBMIT EXIT" : "REQUEST APPROVAL",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _tab(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
              color: active ? primaryBlue : Colors.white, borderRadius: BorderRadius.circular(30)),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(color: active ? Colors.white : primaryBlue, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _chip(String t) {
    bool s = selectedReason == t;

    return GestureDetector(
      onTap: () => setState(() => selectedReason = t),
      child: Container(
        margin: const EdgeInsets.only(right: 10, bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
            color: s ? primaryBlue : Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: primaryBlue.withOpacity(0.3))),
        child: Text(t,
            style: TextStyle(color: s ? Colors.white : primaryBlue, fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color c = status.contains("pending") ? Colors.orange : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(status.replaceAll("_", " ").toUpperCase(),
          style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}