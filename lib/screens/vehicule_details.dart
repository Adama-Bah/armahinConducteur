import 'package:flutter/material.dart';

class VehicleDetailsPage extends StatelessWidget {
  const VehicleDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Column(
          children: [
            Text(
              "Toyota Prius",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "AB 1234",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
      body: ListView(
        children: [
          _buildDocumentItem(
            "Immatriculation du véhicule",
            "Document d'immatriculation",
            "APPROUVÉ",
            Colors.yellow.shade700,
          ),
          _buildDocumentItem(
            "Assurance du véhicule",
            "Expire le : 22 Nov 2020",
            "APPROUVÉ",
            Colors.yellow.shade700,
          ),
          _buildDocumentItem(
            "Permis du véhicule",
            "Expire le : 11 Avr 2022",
            "APPROUVÉ",
            Colors.yellow.shade700,
          ),
          _buildDocumentItem(
            "Détails du prêt du véhicule",
            "Type de document incorrect",
            "NON APPROUVÉ",
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentItem(
      String title, String subtitle, String status, Color statusColor) {
    return Column(
      children: [
        ListTile(
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(subtitle),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
