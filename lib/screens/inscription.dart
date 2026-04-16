import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'connexion.dart'; // Redirection vers Connexion

enum UserSexe { homme, femme }

class ApiConfig {
  static String get baseUrl {
    if (Platform.isAndroid) {
      return "http://192.168.1.171:8081/api";// téléphone physique
    } else {
      return "http://10.0.2.2:8081/api"; // émulateur
    }
  }
}

class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telephoneController = TextEditingController();

  UserSexe? _sexe;
  bool _accepted = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String hint,
      {Widget? prefix, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black54),
      filled: true,
      fillColor: const Color(0xFFF7F7F7),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFFFD700), width: 2),
      ),
      prefixIcon: prefix,
      suffixIcon: suffix,
    );
  }

  bool _validateForm() {
    if (_nomController.text.trim().isEmpty) {
      _showError("Veuillez entrer votre nom");
      return false;
    }
    if (_prenomController.text.trim().isEmpty) {
      _showError("Veuillez entrer votre prénom");
      return false;
    }
    if (_emailController.text.trim().isEmpty ||
        !_emailController.text.contains("@")) {
      _showError("Veuillez entrer un email valide");
      return false;
    }
    if (_telephoneController.text.trim().isEmpty ||
        _telephoneController.text.length < 8) {
      _showError("Veuillez entrer un numéro de téléphone valide");
      return false;
    }
    if (_sexe == null) {
      _showError("Veuillez choisir votre sexe");
      return false;
    }
    if (!_accepted) {
      _showError("Vous devez accepter les conditions d'utilisation");
      return false;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _registerClient() async {
    if (!_validateForm()) return;

    setState(() => _isLoading = true);

    try {
      String fullPhone = "+224${_telephoneController.text.trim()}";
      final url = Uri.parse("${ApiConfig.baseUrl}/conducteurs/register");

      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nom": _nomController.text.trim(),
          "prenom": _prenomController.text.trim(),
          "email": _emailController.text.trim(),
          "telephone": fullPhone,
          "sexe": _sexe == UserSexe.homme ? "HOMME" : "FEMME",
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("userEmail", _emailController.text.trim());
        await prefs.setString("user_phone", fullPhone);
        await prefs.setInt("conducteur_id", data["id"]); // ✅ sauvegarde l’ID

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ConnexionScreen()),
        );
      } else {
        _showError("Erreur enregistrement : ${res.body}");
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        size: 18, color: Colors.black87),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text('Retour',
                      style: TextStyle(color: Colors.black87)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Inscription',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                        controller: _nomController,
                        decoration: _inputDecoration('Nom')),
                    const SizedBox(height: 14),
                    TextField(
                        controller: _prenomController,
                        decoration: _inputDecoration('Prénom')),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration('Email',
                          prefix: const Icon(Icons.email_outlined)),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _telephoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration(
                        'Téléphone',
                        prefix: Padding(
                          padding:
                          const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: Image.asset(
                                  "assets/images/drapeau.png",
                                  width: 24,
                                  height: 16,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('+224',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<UserSexe>(
                      value: _sexe,
                      decoration: _inputDecoration("Sexe",
                          prefix: const Icon(Icons.person_outline)),
                      items: const [
                        DropdownMenuItem(
                            value: UserSexe.homme, child: Text('Homme')),
                        DropdownMenuItem(
                            value: UserSexe.femme, child: Text('Femme')),
                      ],
                      onChanged: (val) => setState(() => _sexe = val),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Checkbox(
                          value: _accepted,
                          onChanged: (v) =>
                              setState(() => _accepted = v ?? false),
                          activeColor: const Color(0xFFFFD700),
                        ),
                        const Expanded(
                          child: Wrap(
                            children: [
                              Text('En vous inscrivant, vous acceptez les '),
                              Text('conditions d\'utilisation',
                                  style: TextStyle(
                                      color: Color(0xFFFFA000),
                                      fontWeight: FontWeight.w600)),
                              Text(' et la '),
                              Text('politique de confidentialité',
                                  style: TextStyle(
                                      color: Color(0xFFFFA000),
                                      fontWeight: FontWeight.w600)),
                              Text('.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD700),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        onPressed: _isLoading ? null : _registerClient,
                        child: _isLoading
                            ? const CircularProgressIndicator(
                            color: Colors.white)
                            : const Text("S'inscrire",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
