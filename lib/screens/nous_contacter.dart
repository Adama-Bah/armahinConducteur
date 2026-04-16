import 'package:flutter/material.dart';

class NousContacter extends StatelessWidget {
  const NousContacter({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Nous contacter",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            const Text(
              "Dernière mise à jour : 05 octobre 2025",
              style: TextStyle(fontSize: 14, color: Colors.black45),
            ),
            const SizedBox(height: 20),

            _sectionTitle("Contactez notre équipe"),
            _sectionText(
              "Si vous avez des questions, suggestions ou problèmes liés à l'application, vous pouvez nous contacter via les moyens suivants :\n\n"
                  "- Email : support@armahin.com\n"
                  "- Téléphone : +224 622 000 000\n"
                  "- Adresse : Armahin Driver, Conakry, Guinée\n\n"
                  "Notre équipe s'engage à répondre rapidement à vos demandes et à assurer le support nécessaire pour votre activité de conducteur.",
            ),

            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 10),

            const Center(
              child: Text(
                "© 2025 Armahin Driver - Tous droits réservés",
                style: TextStyle(fontSize: 14, color: Colors.black45),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  static Widget _sectionText(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15.5,
        color: Colors.black54,
        height: 1.6,
      ),
    );
  }
}
