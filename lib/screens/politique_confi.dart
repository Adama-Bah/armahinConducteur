import 'package:flutter/material.dart';

class PolitiqueConfidentialite extends StatelessWidget {
  const PolitiqueConfidentialite({super.key});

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
          "Politique de confidentialité",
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

            const Text(
              "Bienvenue sur Armahin Driver !",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),

            const Text(
              "Cette politique de confidentialité explique comment Armahin Driver collecte, utilise et protège vos informations personnelles lorsque vous utilisez l’application mobile dédiée aux conducteurs.",
              style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
            ),
            const SizedBox(height: 25),

            _sectionTitle("1. Données collectées"),
            _sectionText(
              "Nous collectons certaines informations nécessaires pour assurer le bon fonctionnement de l’application, notamment :\n\n"
                  "- Vos informations personnelles (nom, prénom, numéro de téléphone, photo de profil) ;\n"
                  "- Les informations relatives à votre véhicule (immatriculation, marque, modèle, assurance) ;\n"
                  "- Votre localisation en temps réel pendant les trajets pour le suivi et la mise en relation avec les clients ;\n"
                  "- Les informations de paiement (dans le respect des normes de sécurité).",
            ),

            _sectionTitle("2. Utilisation des données"),
            _sectionText(
              "Les données collectées servent uniquement à :\n\n"
                  "- Vous connecter avec des clients à proximité ;\n"
                  "- Calculer les trajets et les tarifs ;\n"
                  "- Gérer les paiements et historiques de courses ;\n"
                  "- Améliorer la sécurité et l’expérience utilisateur.",
            ),

            _sectionTitle("3. Partage des données"),
            _sectionText(
              "Armahin Driver ne vend ni ne partage vos données personnelles avec des tiers, sauf dans les cas suivants :\n\n"
                  "- Conformité à la loi ou à une obligation légale ;\n"
                  "- Collaboration avec les autorités en cas d’incident de sécurité ;\n"
                  "- Services partenaires strictement nécessaires au fonctionnement de la plateforme.",
            ),

            _sectionTitle("4. Sécurité des données"),
            _sectionText(
              "Nous mettons en place des mesures techniques et organisationnelles pour protéger vos données contre tout accès, perte ou divulgation non autorisés. "
                  "Cependant, aucune transmission sur Internet n’est totalement sécurisée ; nous vous encourageons donc à protéger vos identifiants d’accès.",
            ),

            _sectionTitle("5. Vos droits"),
            _sectionText(
              "Conformément aux lois en vigueur, vous disposez de droits sur vos données :\n\n"
                  "- Accès, rectification et suppression de vos informations personnelles ;\n"
                  "- Opposition au traitement de vos données ;\n"
                  "- Retrait de votre consentement à tout moment.\n\n"
                  "Pour exercer vos droits, contactez-nous à : support@armahin.com",
            ),

            _sectionTitle("6. Modifications"),
            _sectionText(
              "Armahin se réserve le droit de mettre à jour cette politique de confidentialité. "
                  "Toute modification sera notifiée dans l’application ou par e-mail.",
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

  // --- Widgets pour les titres et paragraphes ---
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
