import 'package:flutter/material.dart';
import 'package:armahinconducteur/screens/trajets.dart';
import 'package:armahinconducteur/screens/evaluation.dart';


import 'modifier_profile.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () {
              // ✅ Redirection vers la page d’édition du profil
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditProfilePage(),
                ),
              );
            },
          ),
        ],
        title: const Text(
          'Profil',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ✅ Header avec avatar + nom + note
          Container(
            color: Colors.black87,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.purpleAccent,
                  backgroundImage: AssetImage('assets/images/image12.png'),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Adama Diallo',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 18),
                      SizedBox(width: 6),
                      Text(
                        '4.89',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ✅ Carte résumé (Trajets & Note)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const TripsPage()),
                    );
                  },
                  child: Column(
                    children: const [
                      Text(
                        "3250",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 22),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Trajets totaux",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(height: 40, width: 1, color: Colors.grey.shade300),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RatingsPage()),
                    );
                  },
                  child: Column(
                    children: const [
                      Text(
                        "4.89",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 22),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Note",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "INFORMATIONS PERSONNELLES",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                    fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: ListView(
              children: const [
                ListTile(
                  leading: Icon(Icons.phone, color: Colors.black54),
                  title: Text("+221 77 660 61 06"),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.email, color: Colors.black54),
                  title: Text("demoapp@gmail.com"),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.language, color: Colors.black54),
                  title: Text("Anglais et Français"),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.location_on, color: Colors.black54),
                  title: Text("Dakar, Sénégal"),
                ),
                Divider(height: 0),
                ListTile(
                  leading: Icon(Icons.phone_in_talk, color: Colors.black54),
                  title: Text("Nous contacter"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
