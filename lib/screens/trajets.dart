import 'package:flutter/material.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  // Exemple de données statiques
  final List<Map<String, dynamic>> trips = const [
    {"date": "Lun, 18 Fév", "trips": 25, "amount": "40 000 FG"},
    {"date": "Mar, 19 Fév", "trips": 20, "amount": "35 000 FG"},
    {"date": "Mer, 20 Fév", "trips": 18, "amount": "32 000 FG"},
    {"date": "Jeu, 21 Fév", "trips": 22, "amount": "38 000 FG"},
    {"date": "Ven, 22 Fév", "trips": 27, "amount": "45 000 FG"},
    {"date": "Sam, 23 Fév", "trips": 30, "amount": "50 000 FG"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes trajets", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView.separated(
        itemCount: trips.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final trip = trips[index];
          return ListTile(
            title: Text(trip["date"], style: const TextStyle(fontWeight: FontWeight.w500)),
            subtitle: Text("${trip["trips"]} trajets"),
            trailing: Text(trip["amount"],
                style: const TextStyle(fontWeight: FontWeight.bold)),
          );
        },
      ),
    );
  }
}
