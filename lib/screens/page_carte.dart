import 'package:flutter/material.dart';

class MapOnlyPage extends StatefulWidget {
  const MapOnlyPage({super.key});

  @override
  State<MapOnlyPage> createState() => _MapOnlyPageState();
}

class _MapOnlyPageState extends State<MapOnlyPage> {
  bool _isOnline = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // --- Image de la carte en arrière-plan ---
          Positioned.fill(
            child: Image.asset(
              "assets/map.png", // mets ton image ici
              fit: BoxFit.cover,
            ),
          ),

          // --- Solde en haut ---
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: const Text(
                  "154.75 \$",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
            ),
          ),

          // --- Profil en haut à droite ---
          Positioned(
            top: 40,
            right: 20,
            child: Stack(
              children: [
                const CircleAvatar(
                  radius: 20,
                  backgroundImage: AssetImage("assets/profile.jpg"), // image locale
                ),
                Positioned(
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      "3",
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- Bouton GO au centre ---
          Center(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.shade900,
              ),
              padding: const EdgeInsets.all(30),
              child: const Text(
                "GO",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // --- Bouton My Location ---
          Positioned(
            bottom: 120,
            right: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              onPressed: () {
                // Ici tu peux ajouter une action
              },
              child: const Icon(Icons.my_location, color: Colors.black),
            ),
          ),

          // --- Barre du bas (statut en ligne / hors ligne) ---
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              color: Colors.white,
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isOnline ? "Vous êtes en ligne" : "Vous êtes hors ligne",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      Switch(
                        value: _isOnline,
                        onChanged: (val) {
                          setState(() {
                            _isOnline = val;
                          });
                        },
                      ),
                      Text(_isOnline ? "En ligne" : "Hors ligne"),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
