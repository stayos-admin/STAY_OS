import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PyqApprovalScreen extends StatelessWidget {
  const PyqApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection('pyq_pending');

    return Scaffold(
      appBar: AppBar(
        title: const Text("PYQ Approval"),
        backgroundColor: const Color(0xff0F2854),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: ref.snapshots(),
        builder: (_, snap) {
          if (!snap.hasData) return const Center(child:CircularProgressIndicator());

          return ListView(
            children: snap.data!.docs.map((d) {
              final data = d.data() as Map<String,dynamic>;
              return Card(
                child: ListTile(
                  title: Text(data['name']),
                  trailing: IconButton(
                    icon: const Icon(Icons.check),
                    onPressed: () async {
                      await FirebaseFirestore.instance
                        .collection('global_pyqs')
                        .doc(data['subject'])
                        .collection('years')
                        .doc(data['year'])
                        .collection('files')
                        .add(data);

                      await d.reference.delete();
                    },
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
