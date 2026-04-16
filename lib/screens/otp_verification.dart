import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// 🔹 Configuration de l' API backend
class ApiConfig {
  static String get baseUrl {
    if (Platform.isAndroid) {
      return "http://192.168.1.171:8081/api"; // 🔧 téléphone physique
    } else {
      return "http://10.0.2.2:8081/api"; // 🔧 émulateur Android Studio
    }
  }
}

class OtpScreen extends StatefulWidget {
  final String telephone;
  const OtpScreen({super.key, required this.telephone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers =
  List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  int _cooldown = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
    _sendOtp(); // Envoi automatique à l'ouverture
  }

  /// ✅ Initialise Firebase correctement
  Future<void> _initializeFirebase() async {
    try {
      await Firebase.initializeApp();
      print("✅ Firebase initialisé avec succès");
    } catch (e) {
      print("⚠️ Erreur d'initialisation Firebase : $e");
    }
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _cooldown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_cooldown == 0) {
        t.cancel();
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  /// 🔹 Envoi du code OTP
  Future<void> _sendOtp() async {
    setState(() => _isLoading = true);
    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/conducteurs/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"telephone": widget.telephone}),
      );

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Code envoyé ✅")),
        );
        _startCooldown();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur envoi OTP : ${res.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur réseau : $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// 🔹 Vérification du code OTP
  Future<void> _verifyOtp() async {
    String otp = _controllers.map((c) => c.text).join();
    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez entrer les 6 chiffres de l’OTP")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/conducteurs/verify-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"telephone": widget.telephone, "otp": otp}),
      );

      print("🛰️ Réponse serveur: ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        // ✅ On vérifie que l'id est bien présent
        if (data["id"] != null) {
          int conducteurId = data["id"] is int
              ? data["id"]
              : int.tryParse(data["id"].toString()) ?? 0;

          // ✅ Enregistrer le token Firebase
          await _enregistrerTokenConducteur(conducteurId);

          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool("isLoggedIn", true);
          await prefs.setString("userPhone", widget.telephone);

          // Redirection vers la page mot de passe
          Navigator.pushReplacementNamed(context, '/mot_de_passe');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Réponse inattendue du serveur.")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : ${res.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur réseau : $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }


  /// 🔹 Enregistre le token Firebase du conducteur dans le backend
  Future<void> _enregistrerTokenConducteur(int conducteurId) async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();

      if (token != null) {
        print("✅ Token Firebase récupéré : $token");

        final res = await http.put(
          Uri.parse("${ApiConfig.baseUrl}/conducteurs/$conducteurId/token"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"token": token}),
         );

        if (res.statusCode == 200) {
          print("✅ Token enregistré dans le backend !");
        } else {
          print("⚠️ Erreur backend : ${res.body}");
        }
      } else {
        print("⚠️ Aucun token Firebase disponible");
      }
    } catch (e) {
      print("❌ Erreur lors de l’envoi du token : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    "Vérification OTP pour ${widget.telephone}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // 🔢 Champs OTP
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, (index) {
                    return SizedBox(
                      width: 45,
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(fontSize: 20),
                        decoration: InputDecoration(
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: (value) {
                          if (value.isNotEmpty && index < 5) {
                            _focusNodes[index + 1].requestFocus();
                          }
                          if (value.isEmpty && index > 0) {
                            _focusNodes[index - 1].requestFocus();
                          }
                        },
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),

                // Bouton vérifier
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD700),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _isLoading ? null : _verifyOtp,
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                      "Vérifier",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Center(
                  child: TextButton(
                    onPressed: (_cooldown > 0 || _isLoading) ? null : _sendOtp,
                    child: Text(
                      _cooldown > 0
                          ? "Renvoyer dans $_cooldown s"
                          : "Renvoyer le code",
                      style: const TextStyle(color: Colors.blue),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),

    );
  }

}
