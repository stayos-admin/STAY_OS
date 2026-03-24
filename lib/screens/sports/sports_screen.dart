import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';

class SportsScreen extends StatefulWidget {
  const SportsScreen({super.key});

  @override
  State<SportsScreen> createState() => _SportsScreenState();
}

class _SportsScreenState extends State<SportsScreen> {
  static const Color primaryBlue = Color(0xFF142B55);
  static const Color lightGrey = Color(0xFFF4F5F7);

  int _selectedCategory = 0;
  final List<String> _categories = ['All', 'Indoor', 'Outdoor', 'Court'];

  final List<_SportItem> _sports = [
    _SportItem(id: 'cricket_1', name: 'Cricket', ground: 'Main Ground', icon: Icons.sports_cricket_rounded, iconColor: Color(0xff059669), bgColor: Color(0xffD1FAE5), tag: 'Outdoor'),
    _SportItem(id: 'basketball_1', name: 'Basketball', ground: 'Court A', icon: Icons.sports_basketball_rounded, iconColor: Color(0xffD97706), bgColor: Color(0xffFEF3C7), tag: 'Court'),
    _SportItem(id: 'tt_1', name: 'Table Tennis', ground: 'Indoor Hall', icon: Icons.sports_tennis_rounded, iconColor: Color(0xff0891B2), bgColor: Color(0xffCFFAFE), tag: 'Indoor'),
    _SportItem(id: 'football_1', name: 'Football', ground: 'Back Ground', icon: Icons.sports_soccer_rounded, iconColor: Color(0xff7C3AED), bgColor: Color(0xffEDE9FE), tag: 'Outdoor'),
    _SportItem(id: 'badminton_1', name: 'Badminton', ground: 'Court B', icon: Icons.sports_handball_rounded, iconColor: Color(0xffDB2777), bgColor: Color(0xffFCE7F3), tag: 'Court'),
    _SportItem(id: 'volleyball_1', name: 'Volleyball', ground: 'Side Ground', icon: Icons.sports_volleyball_rounded, iconColor: Color(0xffEA580C), bgColor: Color(0xffFFF7ED), tag: 'Outdoor'),
  ];

  List<_SportItem> get _filtered {
    if (_selectedCategory == 0) return _sports;
    final tag = _categories[_selectedCategory];
    return _sports.where((s) => s.tag == tag).toList();
  }

  Future<void> _bookSport(_SportItem sport) async {
    final user = AuthService.currentUser;
    final bookingData = {
      "sportId": sport.id,
      "sportName": sport.name,
      "studentName": user?['name'],
      "studentMobile": user?['mobile'],
      "roomNo": user?['room'],
      "startTime": FieldValue.serverTimestamp(),
      "status": "active",
    };
    try {
      await FirebaseFirestore.instance.collection("sports_bookings").doc(sport.id).set(bookingData);
      await FirebaseFirestore.instance.collection("sports_history").add(bookingData);
    } catch (e) { debugPrint("Error: $e"); }
  }

  Future<void> _releaseSport(String sportId) async {
    try {
      await FirebaseFirestore.instance.collection("sports_bookings").doc(sportId).delete();
    } catch (e) { debugPrint("Error: $e"); }
  }

  void _confirmBooking(_SportItem sport) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Book ${sport.name}?"),
        content: Text("Confirm to start your session at ${sport.ground}."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("CANCEL")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () { Navigator.pop(ctx); _bookSport(sport); },
            child: const Text("CONFIRM", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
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
        title: const Text("Sports & Grounds", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("sports_bookings").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: primaryBlue));

          final activeDocs = snapshot.data!.docs;
          final myBooking = activeDocs.where((doc) => doc['studentMobile'] == user?['mobile']).toList();

          bool hasActiveSession = myBooking.isNotEmpty;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── CATEGORY FILTER (Hidden when session is active) ──
              if (!hasActiveSession)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_categories.length, (i) {
                        final selected = _selectedCategory == i;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? primaryBlue : Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: primaryBlue.withOpacity(0.1)),
                            ),
                            child: Text(
                              _categories[i],
                              style: TextStyle(color: selected ? Colors.white : primaryBlue, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),

              // ── MAIN CONTENT (Card or Grid) ──
              Expanded(
                child: hasActiveSession 
                  ? _buildActiveStatusCard(
                      _sports.firstWhere((s) => s.id == myBooking.first['sportId'], orElse: () => _sports.first), 
                      myBooking.first
                    )
                  : _buildSportsGrid(activeDocs),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildActiveStatusCard(_SportItem sport, QueryDocumentSnapshot doc) {
    DateTime? startTime = (doc['startTime'] as Timestamp?)?.toDate();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
          ),
          child: Column(
            children: [
              const Text("ACTIVE SESSION", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12, letterSpacing: 1.2)),
              const SizedBox(height: 30),
              CircleAvatar(radius: 45, backgroundColor: sport.bgColor, child: Icon(sport.icon, color: sport.iconColor, size: 45)),
              const SizedBox(height: 20),
              Text(sport.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryBlue)),
              Text(sport.ground, style: const TextStyle(color: Colors.grey, fontSize: 16)),
              const Divider(height: 60),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _infoTile("Started At", startTime != null ? DateFormat('hh:mm a').format(startTime) : "--:--"),
                  _infoTile("Status", "Playing"),
                ],
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                  onPressed: () => _releaseSport(sport.id),
                  child: const Text("MARK RETURN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSportsGrid(List<QueryDocumentSnapshot> activeBookings) {
    final filteredSports = _filtered;
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 0.88,
      ),
      itemCount: filteredSports.length,
      itemBuilder: (context, index) {
        final sport = filteredSports[index];
        bool isOccupied = activeBookings.any((doc) => doc.id == sport.id);
        return _buildSportCard(sport, isOccupied);
      },
    );
  }

  Widget _buildSportCard(_SportItem sport, bool isOccupied) {
    return Container(
      decoration: BoxDecoration(
        color: isOccupied ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isOccupied ? [] : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 12)],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: isOccupied ? null : () => _confirmBooking(sport),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: sport.bgColor, borderRadius: BorderRadius.circular(14)), child: Icon(sport.icon, color: sport.iconColor, size: 24)),
                  Icon(Icons.circle, color: isOccupied ? Colors.red : Colors.green, size: 10),
                ],
              ),
              const Spacer(),
              Text(sport.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: isOccupied ? Colors.grey : primaryBlue)),
              Text(sport.ground, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              const SizedBox(height: 10),
              Text(isOccupied ? "Occupied" : "Available", style: TextStyle(fontSize: 11, color: isOccupied ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(children: [Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)), const SizedBox(height: 6), Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: primaryBlue))]);
  }
}

class _SportItem {
  final String id, name, ground, tag;
  final IconData icon;
  final Color iconColor, bgColor;
  const _SportItem({required this.id, required this.name, required this.ground, required this.icon, required this.iconColor, required this.bgColor, required this.tag});
}