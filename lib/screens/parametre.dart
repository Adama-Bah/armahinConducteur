import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Widget _buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Paramètres",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // --- Section principale ---
          _buildMenuItem(
            Icons.person,
            "Mon profil",
            onTap: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
          _buildMenuItem(
            Icons.directions_car,
            "Mon véhicule",
            onTap: () {
              Navigator.pushNamed(context, '/vehicule');
            },
          ),
          // 🔹 Ajout de la moto
          _buildMenuItem(
            Icons.motorcycle,
            "Ma moto",
            onTap: () {
              Navigator.pushNamed(context, '/moto');
            },
          ),
          _buildMenuItem(
            Icons.description,
            "Documents personnels",
            onTap: () {
              Navigator.pushNamed(context, '/documents');
            },
          ),
          _buildMenuItem(
            Icons.lock,
            "Changer le mot de passe",
            onTap: () {
              Navigator.pushNamed(context, '/motdepasse');
            },
          ),

          const Divider(height: 30, thickness: 1, color: Colors.grey),

          // --- Section Aide ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: const [
                Icon(Icons.help_outline, color: Colors.grey, size: 20),
                SizedBox(width: 8),
                Text(
                  "AIDE",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          _buildMenuItem(
            Icons.article,
            "Conditions générales",
            onTap: () {
              Navigator.pushNamed(context, '/condition');
            },
          ),
          _buildMenuItem(
            Icons.privacy_tip,
            "Politiques de confidentialité",
            onTap: () {
              Navigator.pushNamed(context, '/politique_confi');
            },
          ),
          _buildMenuItem(
            Icons.info,
            "À propos",
            onTap: () {
              Navigator.pushNamed(context, '/a_propos');
            },
          ),
          _buildMenuItem(
            Icons.phone,
            "Nous contacter",
            onTap: () {
              Navigator.pushNamed(context, '/nous_contacter');
            },
          ),
        ],
      ),
    );
  }
}
