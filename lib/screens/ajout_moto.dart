import 'package:flutter/material.dart';

class AddMotoPage extends StatefulWidget {
  final Map<String, String>? existingMoto; // Moto existante pour modification

  const AddMotoPage({super.key, this.existingMoto});

  @override
  State<AddMotoPage> createState() => _AddMotoPageState();
}

class _AddMotoPageState extends State<AddMotoPage> {
  final _formKey = GlobalKey<FormState>();

  late String marque;
  late String modele;
  late String immatriculation;
  late String couleur;

  @override
  void initState() {
    super.initState();
    // Préremplir si modification
    marque = widget.existingMoto?['marque'] ?? '';
    modele = widget.existingMoto?['modele'] ?? '';
    immatriculation = widget.existingMoto?['immatriculation'] ?? '';
    couleur = widget.existingMoto?['couleur'] ?? '';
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
          widget.existingMoto != null ? "Modifier la moto" : "Ajouter une moto",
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
                  labelText: "Marque de la moto",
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
                  labelText: "Modèle de la moto",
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
                  labelText: "Couleur de la moto",
                  border: UnderlineInputBorder(),
                ),
                onSaved: (value) => couleur = value ?? '',
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      // Retourner la moto modifiée ou ajoutée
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
                    widget.existingMoto != null ? "MODIFIER" : "ENREGISTRER",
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
