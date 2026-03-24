import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final PageController controller = PageController();
  final Color primaryDark = const Color(0xff0F2854);
  final Color accentBlue = const Color(0xff3D63FF);
  final Color bgLight = const Color(0xffF8FAFC); 

  bool isWeekly = false;

  // ── Meal Specific Branding ──
  final Map<String, Color> mealColors = {
    "breakfast": const Color(0xffF59E0B), // Morning Orange
    "lunch": const Color(0xff10B981),     // Noon Green
    "snacks": const Color(0xff8B5CF6),    // Evening Purple
    "dinner": const Color(0xff3D63FF),    // Night Blue
  };

  String getTodayKey() {
    final weekday = DateTime.now().weekday;
    const days = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"];
    return days[weekday - 1];
  }

  /// ── DB OPERATIONS ──
  Future _updateMenu(String day, String meal, List list) async {
    await FirebaseFirestore.instance
        .collection("menu")
        .doc("weekly")
        .update({"$day.$meal": list});
  }

  Future addItem(String day, String meal) async {
    TextEditingController c = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Add Food Item"),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: "e.g. Aloo Paratha"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryDark,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final val = c.text.trim();
              if (val.isEmpty) return;
              final doc = await FirebaseFirestore.instance.collection("menu").doc("weekly").get();
              final data = doc.data() as Map<String, dynamic>;
              List list = List.from(data[day][meal]);
              list.add(val);
              await _updateMenu(day, meal, list);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Add", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future editDelete(String day, String meal, int index, String old) async {
    TextEditingController c = TextEditingController(text: old);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Edit Item"),
        content: TextField(controller: c),
        actions: [
          TextButton(
            onPressed: () async {
              final doc = await FirebaseFirestore.instance.collection("menu").doc("weekly").get();
              final data = doc.data() as Map<String, dynamic>;
              List list = List.from(data[day][meal]);
              list.removeAt(index);
              await _updateMenu(day, meal, list);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryDark,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final newName = c.text.trim();
              if (newName.isEmpty) return;
              final doc = await FirebaseFirestore.instance.collection("menu").doc("weekly").get();
              final data = doc.data() as Map<String, dynamic>;
              List list = List.from(data[day][meal]);
              list[index] = newName;
              await _updateMenu(day, meal, list);
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// ── UI COMPONENTS ──

  Widget buildFoodChip(String text, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        margin: const EdgeInsets.only(right: 10, bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.black.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
          ],
        ),
        child: Text(
          text,
          style: TextStyle(fontWeight: FontWeight.w600, color: primaryDark.withOpacity(0.8), fontSize: 14),
        ),
      ),
    );
  }

  Widget mealCard(String day, String title, String key, List items, bool editable, IconData icon) {
    Color themeColor = mealColors[key] ?? primaryDark;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: themeColor, size: 22),
              ),
              const SizedBox(width: 14),
              Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDark)),
              const Spacer(),
              if (editable)
                IconButton(
                  onPressed: () => addItem(day, key),
                  icon: Icon(Icons.add_circle_rounded, color: primaryDark.withOpacity(0.4)),
                )
            ],
          ),
          const SizedBox(height: 15),
          Wrap(
            children: items.asMap().entries.map((e) {
              return buildFoodChip(e.value, onTap: editable ? () => editDelete(day, key, e.key, e.value) : null);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget todayMenu() {
    final role = AuthService.currentRole;
    final editable = role == "mess_coordinator";
    final today = getTodayKey();

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection("menu").doc("weekly").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xff0F2854)));
        final data = snapshot.data!.data() as Map<String, dynamic>;
        final dayData = data[today];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(today.toUpperCase(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: accentBlue, letterSpacing: 1.5)),
            Text("Today's Menu", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryDark)),
            const SizedBox(height: 25),
            mealCard(today, "Breakfast", "breakfast", dayData["breakfast"], editable, Icons.coffee_rounded),
            mealCard(today, "Lunch", "lunch", dayData["lunch"], editable, Icons.wb_sunny_rounded),
            mealCard(today, "Evening Snacks", "snacks", dayData["snacks"], editable, Icons.bakery_dining_rounded),
            mealCard(today, "Dinner", "dinner", dayData["dinner"], editable, Icons.nights_stay_rounded),
          ],
        );
      },
    );
  }

  Widget weeklyMenu() {
    final role = AuthService.currentRole;
    final editable = role == "mess_coordinator";

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection("menu").doc("weekly").snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xff0F2854)));
        final data = snapshot.data!.data() as Map<String, dynamic>;
        final List<String> weekOrder = ["monday", "tuesday", "wednesday", "thursday", "friday", "saturday", "sunday"];

        return ListView(
          padding: const EdgeInsets.all(20),
          children: weekOrder.map((day) {
            final dayData = data[day];
            return Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(day.toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold, color: primaryDark, fontSize: 18)),
                children: [
                  mealCard(day, "Breakfast", "breakfast", dayData["breakfast"], editable, Icons.coffee_rounded),
                  mealCard(day, "Lunch", "lunch", dayData["lunch"], editable, Icons.wb_sunny_rounded),
                  mealCard(day, "Snacks", "snacks", dayData["snacks"], editable, Icons.bakery_dining_rounded),
                  mealCard(day, "Dinner", "dinner", dayData["dinner"], editable, Icons.nights_stay_rounded),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      
      body: Column(
        children: [
          const SizedBox(height: 15),
          // ── PREMIUM TOGGLE SWITCH ──
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                _buildTabButton("Today", !isWeekly, 0),
                _buildTabButton("Weekly", isWeekly, 1),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: controller,
              onPageChanged: (i) => setState(() => isWeekly = i == 1),
              children: [todayMenu(), weeklyMenu()],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, bool isActive, int index) {
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.ease),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.all(4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isActive ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)] : [],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isActive ? primaryDark : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}