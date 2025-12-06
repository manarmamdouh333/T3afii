import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ReadPatientsPage(),
    );
  }
}

class ReadPatientsPage extends StatefulWidget {
  const ReadPatientsPage({super.key});

  @override
  State<ReadPatientsPage> createState() => _ReadPatientsPageState();
}

class _ReadPatientsPageState extends State<ReadPatientsPage> {
  final TextEditingController idController = TextEditingController();
  Future<List<Map<String, dynamic>>>? futurePatients;

  @override
  void initState() {
    super.initState();
    futurePatients = readPatients();
  }

  Future<List<Map<String, dynamic>>> readPatients({String? documentId}) async {
    try {
      if (documentId != null && documentId.isNotEmpty) {
        final doc = await FirebaseFirestore.instance
            .collection("recoveree")
            .doc(documentId)
            .get();
        if (doc.exists) {
          final data = doc.data()!;
          return [
            {
              "id": doc.id,
              "name": data['name'] ?? 'N/A',
              "email": data['email'] ?? 'N/A',
              "age": data['age'] ?? 'N/A',
              "risklevel": data['risklevel'] ?? 'N/A',
            }
          ];
        } else {
          return [];
        }
      } else {
        final snapshot =
            await FirebaseFirestore.instance.collection("recoveree").get();
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            "id": doc.id,
            "name": data['name'] ?? 'N/A',
            "email": data['email'] ?? 'N/A',
            "age": data['age'] ?? 'N/A',
            "risklevel": data['risklevel'] ?? 'N/A',
          };
        }).toList();
      }
    } catch (e) {
      print("Error: $e");
      return [];
    }
  }

  void search() {
    setState(() {
      futurePatients = readPatients(documentId: idController.text.trim());
    });
  }

  Color getCardColor(String? riskLevel) {
    if (riskLevel == null) return Colors.grey.shade200;

    switch (riskLevel.toLowerCase()) {
      case 'relapsed':
        return Colors.red.shade300;
      case 'at risk':
        return Colors.orange.shade300;
      case 'stable':
        return Colors.green.shade300;
      default:
        return Colors.grey.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Read Patients")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: idController,
              decoration: const InputDecoration(
                labelText: "Enter Patient Document ID (optional)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: search,
              child: const Text("Search"),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: futurePatients,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No patients found."));
                  }

                  final patients = snapshot.data!;
                  return ListView.builder(
                    itemCount: patients.length,
                    itemBuilder: (context, i) {
                      final patient = patients[i];
                      final color = getCardColor(patient['risklevel'] as String?);
                      return Card(
                        color: color,
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          title: Text("Name: ${patient['name']}"),
                          subtitle: Text(
                            "ID: ${patient['id']}\n"
                            "Email: ${patient['email']}\n"
                            "Age: ${patient['age']}\n"
                            "Risk Level: ${patient['risklevel']}",
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
