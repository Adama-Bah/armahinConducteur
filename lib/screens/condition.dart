import 'package:flutter/material.dart';

class ConditionsGenerales extends StatelessWidget {
  const ConditionsGenerales({super.key});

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
          "Conditions générales",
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

            _sectionTitle("1. Conditions générales"),
            _sectionText(
              "L'utilisation de l'application Armahin Driver implique l'acceptation des présentes conditions générales :\n\n"
                  "- Vous devez être un conducteur autorisé et disposer d'un véhicule conforme aux normes locales.\n"
                  "- Vous êtes responsable de la sécurité et du respect des lois en vigueur lors de l'utilisation de l'application.\n"
                  "- Armahin Driver se réserve le droit de suspendre ou supprimer un compte en cas de non-respect des règles.\n"
                  "- Les tarifs, paiements et commissions sont définis par la plateforme et peuvent être modifiés après notification.\n"
                  "- Toute utilisation abusive, fraude ou activité illégale entraînera des sanctions conformément à la loi.",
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
