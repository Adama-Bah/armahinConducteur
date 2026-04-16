import 'package:flutter/material.dart';

class PortefeuillePage extends StatefulWidget {
  const PortefeuillePage({super.key});

  @override
  State<PortefeuillePage> createState() => _PortefeuillePageState();
}

class _PortefeuillePageState extends State<PortefeuillePage> {
  final TextEditingController _montantController = TextEditingController();
  bool afficherPageAjout = false; // pour alterner entre portefeuille et ajout argent

  void _choisirMontantRapide(String montant) {
    _montantController.text = montant;
  }

  Widget _boutonMontantRapide(String montant) {
    return OutlinedButton(
      onPressed: () => _choisirMontantRapide(montant),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Colors.amber),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text("+$montant", style: const TextStyle(color: Colors.amber)),
    );
  }

  Widget _methodePaiement() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Image.asset("assets/images/img.png", height: 35),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Orange Money",
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
            ),
          ),
          const Text("•••• 6789", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _pageAjouterArgent() {
    return Padding(
      padding: const EdgeInsets.all(18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Solde disponible",
              style: TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(height: 4),
          const Text("54 750 FG",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),

          const SizedBox(height: 20),

          TextField(
            controller: _montantController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Montant à ajouter",
              border: OutlineInputBorder(),
              prefixText: "FG ",
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _boutonMontantRapide("10 000"),
              _boutonMontantRapide("20 000"),
              _boutonMontantRapide("50 000"),
            ],
          ),

          const SizedBox(height: 30),

          const Text("Depuis le compte",
              style: TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 10),
          _methodePaiement(),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD700),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (_montantController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Veuillez entrer un montant")),
                  );
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        "Demande d’ajout envoyée : ${_montantController.text} FG"),
                  ),
                );
              },
              child: const Text(
                "ENVOYER LA DEMANDE",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pagePortefeuille() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          color: Colors.white,
          padding: const EdgeInsets.all(20),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text("Solde total",
                  style: TextStyle(color: Colors.grey, fontSize: 14)),
              SizedBox(height: 4),
              Text("54 750 FG",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26)),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Boutons sous le titre
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton(
              onPressed: () {},
              child: const Text("RETIRER",
                  style: TextStyle(
                      color: Colors.amber, fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  afficherPageAjout = true;
                });
              },
              child: const Text("AJOUTER DE L’ARGENT",
                  style: TextStyle(
                      color: Colors.amber, fontWeight: FontWeight.bold)),
            ),
          ],
        ),

        const Divider(),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text("AVRIL 2019",
                  style: TextStyle(
                      color: Colors.grey, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              _transactionTile("Ajouté au portefeuille", "+40 000 FG",
                  "1 Fév. 2019 • #123467", Icons.account_balance_wallet),
              _transactionTile("Course déduite", "-40 000 FG",
                  "1 Fév. 2019 • #123468", Icons.directions_car),
              _transactionTile("Retrait vers portefeuille", "-20 000 FG",
                  "2 Fév. 2019 • #123469", Icons.account_balance),
              _transactionTile("Ajouté au portefeuille", "+50 000 FG",
                  "3 Fév. 2019 • #123470", Icons.account_balance_wallet),
            ],
          ),
        ),
      ],
    );
  }

  Widget _transactionTile(
      String titre, String montant, String sousTitre, IconData icone) {
    return ListTile(
      leading: Icon(icone, color: Colors.blue),
      title: Text(titre, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(sousTitre, style: const TextStyle(color: Colors.grey)),
      trailing: Text(
        montant,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: montant.contains("-") ? Colors.red : Colors.green,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title:
        const Text("Portefeuille", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: afficherPageAjout ? _pageAjouterArgent() : _pagePortefeuille(),
    );
  }
}
