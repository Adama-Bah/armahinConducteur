import 'package:flutter/material.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text("Résumé", style: TextStyle(color: Colors.black)),
          centerTitle: true,
          bottom: TabBar(
            indicatorColor: Colors.amber,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(child: Text("AUJOURD'HUI")),
              Tab(child: Text("HEBDOMADAIRE")),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // ---------------- AUJOURD'HUI ----------------
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildTopCard(amountText: "547 500 GNF", subtitle: "Lun, 18 Fév 2025"),
                  const SizedBox(height: 14),
                  _buildThreeStats(trips: "15", hours: "8:30", cashTrip: "224 800 GNF"),
                  const Divider(height: 1),
                  _buildTripItem("3:32", "Marché Madina", "40 000 GNF", "Payé en espèces"),
                  _buildTripItem("4:10", "Aéroport Gbessia", "55 000 GNF", "Payé par carte"),
                  _buildTripItem("5:15", "Kipe Taouyah", "35 000 GNF", "Payé en espèces"),
                  const SizedBox(height: 30),
                ],
              ),
            ),

            // ---------------- HEBDOMADAIRE ----------------
            SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildTopCard(amountText: "1 547 500 GNF", subtitle: "Semaine du 18 Fév 2025"),
                  const SizedBox(height: 14),
                  _buildThreeStats(trips: "45", hours: "38:30", cashTrip: "994 800 GNF"),
                  const Divider(height: 1),
                  _buildDaySummary("Lun, 18 Fév", "25 trajets", "400 000 GNF"),
                  _buildDaySummary("Mar, 19 Fév", "20 trajets", "350 000 GNF"),
                  _buildDaySummary("Mer, 20 Fév", "22 trajets", "380 000 GNF"),
                  _buildDaySummary("Jeu, 21 Fév", "18 trajets", "310 000 GNF"),
                  _buildDaySummary("Ven, 22 Fév", "25 trajets", "420 000 GNF"),
                  _buildDaySummary("Sam, 23 Fév", "26 trajets", "390 000 GNF"),
                  _buildDaySummary("Dim, 24 Fév", "24 trajets", "350 000 GNF"),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopCard({required String amountText, required String subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
              ),
              child: Text(amountText,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
            ),
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildThreeStats({required String trips, required String hours, required String cashTrip}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Row(
        children: [
          Expanded(child: _statBox(label: "Trajets", value: trips)),
          const SizedBox(width: 8),
          Expanded(child: _statBox(label: "Heures en ligne", value: hours)),
          const SizedBox(width: 8),
          Expanded(child: _statBox(label: "Courses en espèces", value: cashTrip)),
        ],
      ),
    );
  }

  Widget _statBox({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildTripItem(String time, String location, String price, String payment) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(time, style: const TextStyle(color: Colors.grey)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(location, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(payment, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildDaySummary(String day, String trips, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(trips, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
