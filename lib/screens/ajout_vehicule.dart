import 'package:flutter/material.dart';

class AddVehiclePage extends StatefulWidget {
  final Map<String, String>? existingVehicle; // ✅ Paramètre facultatif pour modification

  const AddVehiclePage({super.key, this.existingVehicle});

  @override
  State<AddVehiclePage> createState() => _AddVehiclePageState();
}

class _AddVehiclePageState extends State<AddVehiclePage> {
  final _formKey = GlobalKey<FormState>();

  late String marque;
  late String modele;
  late String immatriculation;
  late String couleur;

  @override
  void initState() {
    super.initState();
    // Préremplir si modification
    marque = widget.existingVehicle?['marque'] ?? '';
    modele = widget.existingVehicle?['modele'] ?? '';
    immatriculation = widget.existingVehicle?['immatriculation'] ?? '';
    couleur = widget.existingVehicle?['couleur'] ?? '';
  }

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
        title: Text(
          widget.existingVehicle != null ? "Modifier le véhicule" : "Ajouter un véhicule",
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Marque
              TextFormField(
                initialValue: marque,
                decoration: const InputDecoration(
                  labelText: "Marque du véhicule",
                  border: UnderlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Veuillez entrer la marque" : null,
                onSaved: (value) => marque = value!,
              ),
              const SizedBox(height: 16),

              // Modèle
              TextFormField(
                initialValue: modele,
                decoration: const InputDecoration(
                  labelText: "Modèle",
                  border: UnderlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Veuillez entrer le modèle" : null,
                onSaved: (value) => modele = value!,
              ),
              const SizedBox(height: 16),

              // Immatriculation
              TextFormField(
                initialValue: immatriculation,
                decoration: const InputDecoration(
                  labelText: "Numéro d'immatriculation",
                  border: UnderlineInputBorder(),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? "Veuillez entrer le numéro" : null,
                onSaved: (value) => immatriculation = value!,
              ),
              const SizedBox(height: 16),

              // Couleur
              TextFormField(
                initialValue: couleur,
                decoration: const InputDecoration(
                  labelText: "Couleur du véhicule",
                  border: UnderlineInputBorder(),
                ),
                onSaved: (value) => couleur = value ?? '',
              ),
              const SizedBox(height: 32),

              // Bouton ENREGISTRER ou MODIFIER
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      // Retourner le véhicule modifié ou ajouté
                      Navigator.pop(context, {
                        'marque': marque,
                        'modele': modele,
                        'immatriculation': immatriculation,
                        'couleur': couleur,
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    widget.existingVehicle != null ? "MODIFIER" : "ENREGISTRER",
                    style: const TextStyle(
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
      ),
    );
  }
}
