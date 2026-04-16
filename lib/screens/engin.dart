import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'constant.dart';
import 'redirection_ecran_accueil.dart';

enum TypeEngin { vehicule, moto }

class AddEnginPage extends StatefulWidget {
  const AddEnginPage({super.key});

  @override
  State<AddEnginPage> createState() => _AddEnginPageState();
}

class _AddEnginPageState extends State<AddEnginPage> {
  final _formKey = GlobalKey<FormState>();
  TypeEngin? _selectedType;
  String numeroEngin = '';
  String numeroLicence = '';
  String couleurEngin = '';
  bool _isLoading = false;

  String getEnginLabel(TypeEngin type) {
    switch (type) {
      case TypeEngin.vehicule:
        return "Véhicule";
      case TypeEngin.moto:
        return "Moto";
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _saveEngin() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final conducteurId = prefs.getInt("conducteur_id");

      if (conducteurId == null) {
        _showError("Erreur : utilisateur non identifié ❌");
        setState(() => _isLoading = false);
        return;
      }

      final enginData = {
        "typeEngin": _selectedType.toString().split('.').last,
        "numeroEngin": numeroEngin,
        "numeroDeLicence": numeroLicence,
        "couleurEngin": couleurEngin
      };

      // ✅ Utilisation directe du baseUrl depuis constants.dart
      final url = Uri.parse("$baseUrl/api/conducteurs/engin/$conducteurId");
      print("📡 Envoi vers : $url");
      print("📦 Données : $enginData");

      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(enginData),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Engin enregistré avec succès ✅"),
            backgroundColor: Colors.green,
          ),
        );

        Future.delayed(const Duration(seconds: 1), () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const SuccessDialog()),
          );
        });
      } else {
        _showError("Erreur lors de l’enregistrement : ${response.body}");
      }
    } catch (e) {
      _showError("Erreur réseau : $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Enregistrer un engin",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<TypeEngin>(
                decoration: const InputDecoration(labelText: "Type d'engin"),
                value: _selectedType,
                items: TypeEngin.values
                    .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(getEnginLabel(e)),
                ))
                    .toList(),
                onChanged: (val) => setState(() => _selectedType = val),
                validator: (v) =>
                v == null ? "Sélectionnez un type d'engin" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration:
                const InputDecoration(labelText: "Numéro d'engin"),
                onSaved: (v) => numeroEngin = v!.trim(),
                validator: (v) =>
                v!.isEmpty ? "Entrez le numéro d'engin" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration:
                const InputDecoration(labelText: "Numéro de licence"),
                onSaved: (v) => numeroLicence = v!.trim(),
                validator: (v) =>
                v!.isEmpty ? "Entrez le numéro de licence" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration:
                const InputDecoration(labelText: "Couleur de l'engin"),
                onSaved: (v) => couleurEngin = v!.trim(),
                validator: (v) =>
                v!.isEmpty ? "Entrez la couleur de l'engin" : null,
              ),
              const SizedBox(height: 30),
              SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveEngin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFD700),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Enregistrer",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
