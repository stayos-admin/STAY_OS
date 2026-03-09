import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';

class WashingScreen extends StatefulWidget {
  const WashingScreen({super.key});

  @override
  State<WashingScreen> createState() => _WashingScreenState();
}

class _WashingScreenState extends State<WashingScreen> {

  final FirebaseFirestore db = FirebaseFirestore.instance;

  int machines = 4;

  String studentId = "";
  String name = "";
  String roomNo = "";
  String role = "";

  String? selectedSlot;
  String? bookedSlot;
  String? bookingDocId;

  final Color primary = const Color(0xff0F2854);
  final Color slotBlue = const Color.fromARGB(255, 41, 70, 108);
  final Color selectedBlue = const Color(0xff5B8DBD);
  final Color bookedGreen = const Color(0xff4CAF50);

  List<String> morningSlots = [];
  List<String> eveningSlots = [];

  @override
  void initState() {
    super.initState();
    loadUser();
    generateSlots();
    loadMachines();
  }

  /// LOAD USER
  void loadUser() {

    final user = AuthService.currentUser;

    if (user != null) {

      studentId = user['mobile'];
      name = user['name'];
      roomNo = user['room'];
      role = user['role'];

      checkUserBooking();
    }
  }

  /// CHECK EXISTING BOOKING
  Future<void> checkUserBooking() async {

    String today = DateFormat("yyyy-MM-dd").format(DateTime.now());

    final q = await db
        .collection("washing_bookings")
        .where("studentId", isEqualTo: studentId)
        .where("date", isEqualTo: today)
        .get();

    if(q.docs.isNotEmpty){

      setState(() {
        bookedSlot = q.docs.first["slot"];
        bookingDocId = q.docs.first.id;
      });

    }
  }

  /// GENERATE SLOTS
  void generateSlots(){

    DateTime start = DateTime(0,0,0,6,0);
    DateTime end = DateTime(0,0,0,22,0);

    while(start.isBefore(end)){

      DateTime next = start.add(const Duration(minutes:30));

      String slot =
          "${DateFormat.jm().format(start)} - ${DateFormat.jm().format(next)}";

      if(start.hour < 12){
        morningSlots.add(slot);
      }else{
        eveningSlots.add(slot);
      }

      start = next;
    }
  }

  /// LOAD MACHINE COUNT
  Future<void> loadMachines() async {

    final doc = await db
        .collection("global_pygs")
        .doc("washing_config")
        .get();

    if(doc.exists){
      setState(() {
        machines = doc["machines"];
      });
    }
  }

  /// SLOT COUNT
  Future<int> getSlotCount(String slot) async {

    final q = await db
        .collection("washing_bookings")
        .where("slot", isEqualTo: slot)
        .get();

    return q.docs.length;
  }

  /// CONFIRM BOOKING
  Future<void> confirmBooking() async {

    if(selectedSlot == null) return;

    final doc = await db.collection("washing_bookings").add({

      "createdAt": Timestamp.now(),
      "date": DateFormat("yyyy-MM-dd").format(DateTime.now()),
      "name": name,
      "roomNo": roomNo,
      "slot": selectedSlot,
      "studentId": studentId

    });

    setState(() {

      bookedSlot = selectedSlot;
      bookingDocId = doc.id;
      selectedSlot = null;

    });
  }

  /// CANCEL BOOKING
  Future<void> cancelBooking() async {

    if(bookingDocId == null) return;

    await db
        .collection("washing_bookings")
        .doc(bookingDocId)
        .delete();

    setState(() {

      bookedSlot = null;
      bookingDocId = null;

    });
  }

  Widget buildSlots(List<String> slots){

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: slots.length,

      gridDelegate:
      const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.2,
      ),

      itemBuilder: (context,index){

        String slot = slots[index];

        return FutureBuilder(
          future: getSlotCount(slot),
          builder: (context,snapshot){

            int booked = snapshot.data ?? 0;
            int left = machines - booked;

            Color color = slotBlue;

            if(selectedSlot == slot){
              color = selectedBlue;
            }

            if(bookedSlot == slot){
              color = bookedGreen;
            }

            return GestureDetector(

              onTap: bookedSlot != null
                  ? null
                  : (){
                      setState(() {
                        selectedSlot = slot;
                      });
                    },

              child: Container(

                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),

                padding: const EdgeInsets.all(8),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    Text(
                      slot,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),

                    const SizedBox(height:4),

                    Text(
                      bookedSlot == slot
                          ? "Booked"
                          : "$left left",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    )

                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context){

    return Scaffold(

      backgroundColor: const Color(0xffE9E9E9),

      appBar: AppBar(
        backgroundColor: primary,
         iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Washing",
          style: TextStyle(
              color: Colors.white,
              // fontSize: 28,
              fontFamily: "Caveat",
              // fontWeight: FontWeight.bold),
              
      ) 
      ),
      ),

      body: Column(
        children: [

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  const Text(
                    "Morning Slots",
                    style: TextStyle(
                        fontSize: 20,
                        fontFamily: "Caveat",
                        fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height:12),

                  buildSlots(morningSlots),

                  const SizedBox(height:25),

                  const Text(
                    "Evening Slots",
                    style: TextStyle(
                        fontSize: 20,
                        fontFamily: "Caveat",
                        fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height:12),

                  buildSlots(eveningSlots),

                  const SizedBox(height:100),
                ],
              ),
            ),
          ),

          /// BOTTOM PANEL
          if(selectedSlot != null || bookedSlot != null)

            Container(
              height:80,
              padding: const EdgeInsets.symmetric(horizontal:16),
              color: Colors.white,

              child: Row(
                children: [

                  Expanded(
                    child: Text(
                      selectedSlot ?? bookedSlot!,
                      style: const TextStyle(
                        fontSize:18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  if(selectedSlot != null)
                    TextButton(
                      onPressed: (){
                        setState(() {
                          selectedSlot = null;
                        });
                      },
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.purple,fontSize:16),
                      ),
                    ),

                  if(selectedSlot != null)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          shape: const StadiumBorder()),
                      onPressed: confirmBooking,
                      child: const Text(
                        "Confirm",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),

                  if(bookedSlot != null)
                    TextButton(
                      onPressed: cancelBooking,
                      child: const Text(
                        "Cancel",
                        style: TextStyle(color: Colors.purple,fontSize:16),
                      ),
                    )

                ],
              ),
            )
        ],
      ),
    );
  }
}