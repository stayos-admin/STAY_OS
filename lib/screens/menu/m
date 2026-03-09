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
  final primary = const Color(0xff0F2854);

  bool isWeekly = false;

  String getTodayKey(){
    final weekday = DateTime.now().weekday;

    const days = [
      "monday",
      "tuesday",
      "wednesday",
      "thursday",
      "friday",
      "saturday",
      "sunday"
    ];

    return days[weekday-1];
  }

  /// ADD ITEM
  Future addItem(String day,String meal) async {

    TextEditingController c = TextEditingController();

    showDialog(
      context: context,
      builder: (_){
        return AlertDialog(
          title: const Text("Add Item"),
          content: TextField(controller: c),
          actions: [

            TextButton(
              onPressed: () async{

                final val = c.text.trim();

                if(val.isEmpty) return;

                final doc = await FirebaseFirestore.instance
                    .collection("menu")
                    .doc("weekly")
                    .get();

                final data = doc.data() as Map<String,dynamic>;

                List list = List.from(data[day][meal]);

                list.add(val);

                await FirebaseFirestore.instance
                    .collection("menu")
                    .doc("weekly")
                    .update({
                  "$day.$meal":list
                });

                Navigator.pop(context);
              },
              child: const Text("Add"),
            )
          ],
        );
      }
    );
  }

  /// EDIT OR DELETE
  Future editDelete(String day,String meal,int index,String old) async{

    TextEditingController c = TextEditingController(text: old);

    showDialog(
      context: context,
      builder: (_){

        return AlertDialog(
          title: const Text("Edit Item"),
          content: TextField(controller: c),

          actions: [

            TextButton(
              onPressed: () async{

                final doc = await FirebaseFirestore.instance
                    .collection("menu")
                    .doc("weekly")
                    .get();

                final data = doc.data() as Map<String,dynamic>;

                List list = List.from(data[day][meal]);

                list.removeAt(index);

                await FirebaseFirestore.instance
                    .collection("menu")
                    .doc("weekly")
                    .update({
                  "$day.$meal":list
                });

                Navigator.pop(context);
              },
              child: const Text("Delete"),
            ),

            TextButton(
              onPressed: () async{

                final newName = c.text.trim();

                if(newName.isEmpty) return;

                final doc = await FirebaseFirestore.instance
                    .collection("menu")
                    .doc("weekly")
                    .get();

                final data = doc.data() as Map<String,dynamic>;

                List list = List.from(data[day][meal]);

                list[index] = newName;

                await FirebaseFirestore.instance
                    .collection("menu")
                    .doc("weekly")
                    .update({
                  "$day.$meal":list
                });

                Navigator.pop(context);
              },
              child: const Text("Save"),
            )
          ],
        );
      }
    );
  }

  Widget buildChip(String text,{VoidCallback? onTap}){

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal:14,vertical:8),
        margin: const EdgeInsets.only(right:8,bottom:10),

        decoration: BoxDecoration(
          color: const Color(0xffE6EEF9),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: const Color(0xff2F5EA8)),
        ),

        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Color(0xff0F2854),
          ),
        ),
      ),
    );
  }

  Widget plusButton(VoidCallback onTap){

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        margin: const EdgeInsets.only(right:8,bottom:10),

        decoration: BoxDecoration(
          color: primary,
          shape: BoxShape.circle,
        ),

        child: const Icon(Icons.add,color:Colors.white,size:18),
      ),
    );
  }

  Widget mealSection(String day,String title,String key,List items,bool editable){

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          title,
          style: const TextStyle(
            fontSize:18,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height:10),

        Wrap(
          children: [

            ...items.asMap().entries.map((e){

              final i = e.key;
              final item = e.value;

              return buildChip(
                item,
                onTap: editable
                    ? (){
                        editDelete(day,key,i,item);
                      }
                    : null,
              );
            }),

            if(editable)
              plusButton((){
                addItem(day,key);
              })
          ],
        ),

        const SizedBox(height:20),
      ],
    );
  }

  Widget todayMenu(){

    final role = AuthService.currentRole;
    final editable = role == "mess_coordinator";

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("menu")
          .doc("weekly")
          .snapshots(),

      builder: (context,snapshot){

        if(!snapshot.hasData){
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String,dynamic>;

        final today = getTodayKey();

        final dayData = data[today];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [

            Text(
              today.toUpperCase(),
              style: const TextStyle(
                fontSize:22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height:20),

            mealSection(today,"Breakfast","breakfast",dayData["breakfast"],editable),
            mealSection(today,"Lunch","lunch",dayData["lunch"],editable),
            mealSection(today,"Evening Snacks","snacks",dayData["snacks"],editable),
            mealSection(today,"Dinner","dinner",dayData["dinner"],editable),
          ],
        );
      },
    );
  }

  Widget weeklyMenu(){

    final role = AuthService.currentRole;
    final editable = role == "mess_coordinator";

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("menu")
          .doc("weekly")
          .snapshots(),

      builder: (context,snapshot){

        if(!snapshot.hasData){
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String,dynamic>;

        return ListView(
          padding: const EdgeInsets.all(16),

          children: data.keys.map((day){

            final dayData = data[day];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  day.toUpperCase(),
                  style: const TextStyle(
                    fontSize:20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height:10),

                mealSection(day,"Breakfast","breakfast",dayData["breakfast"],editable),
                mealSection(day,"Lunch","lunch",dayData["lunch"],editable),
                mealSection(day,"Snacks","snacks",dayData["snacks"],editable),
                mealSection(day,"Dinner","dinner",dayData["dinner"],editable),

                const Divider(),
                const SizedBox(height:10),
              ],
            );

          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context){

    final role = AuthService.currentRole;
    final isCoordinator = role == "mess_coordinator";

    return Scaffold(

      backgroundColor: const Color(0xffEDEDED),

      body: Column(
        children: [

          const SizedBox(height:10),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              GestureDetector(
                onTap: (){
                  controller.animateToPage(
                    0,
                    duration: const Duration(milliseconds:300),
                    curve: Curves.ease,
                  );
                },

                child: Text(
                  "Today's Menu",
                  style: TextStyle(
                    fontSize:18,
                    fontWeight: FontWeight.bold,
                    color: isWeekly
                        ? Colors.grey
                        : const Color(0xff0F2854),
                  ),
                ),
              ),

              const SizedBox(width:30),

              GestureDetector(
                onTap: (){
                  controller.animateToPage(
                    1,
                    duration: const Duration(milliseconds:300),
                    curve: Curves.ease,
                  );
                },

                child: Text(
                  "Weekly Menu",
                  style: TextStyle(
                    fontSize:18,
                    fontWeight: FontWeight.bold,
                    color: isWeekly
                        ? const Color(0xff0F2854)
                        : Colors.grey,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height:10),

          Expanded(
            child: PageView(
              controller: controller,

              onPageChanged: (i){
                setState(() {
                  isWeekly = i==1;
                });
              },

              children: [
                todayMenu(),
                weeklyMenu(),
              ],
            ),
          )
        ],
      ),

      floatingActionButton: isCoordinator
          ? FloatingActionButton(
              backgroundColor: primary,
              onPressed: (){},
              child: const Icon(Icons.edit),
            )
          : null,
    );
  }
}