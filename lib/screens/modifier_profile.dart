import 'package:flutter/material.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // ✅ Contrôleurs avec valeurs existantes (à remplacer par les vraies données utilisateur)
  final TextEditingController _nomController = TextEditingController(text: "Diallo");
  final TextEditingController _prenomController = TextEditingController(text: "Adama");
  final TextEditingController _emailController = TextEditingController(text: "demoapp@gmail.com");
  final TextEditingController _phoneController = TextEditingController(text: "776606106");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Modifier le profil",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // ✅ Corps principal
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Champ Nom
            const Text(
              "Nom",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Entrez votre nom",
              ),
            ),

            const SizedBox(height: 20),

            // Champ Prénom
            const Text(
              "Prénom",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Entrez votre prénom",
              ),
            ),

            const SizedBox(height: 20),

            // Champ Adresse e-mail
            const Text(
              "Adresse e-mail",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "exemple@email.com",
              ),
            ),

            const SizedBox(height: 20),

            // Champ Numéro de téléphone
            const Text(
              "Numéro de téléphone",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 25,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    image: const DecorationImage(
                      image: AssetImage("assets/images/drapeau.png"), // 🇬🇳
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  "+224",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Numéro de téléphone",
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // ✅ Bouton Enregistrer
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // ajout de la logique d’envoi au backend
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Profil mis à jour avec succès ✅"),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "ENREGISTRER",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
