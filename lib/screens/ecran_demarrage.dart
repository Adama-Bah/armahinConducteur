import 'dart:async';
import 'package:flutter/material.dart';

class EcranDemarrage extends StatefulWidget {
  final bool isFirstTime;

  const EcranDemarrage({super.key, required this.isFirstTime});

  @override
  State<EcranDemarrage> createState() => _EcranDemarrageState();
}

class _EcranDemarrageState extends State<EcranDemarrage> {
  @override
  void initState() {
    super.initState();

    // Redirection après 10 secondes
    Timer(const Duration(seconds: 10), () {
      if (widget.isFirstTime) {
        Navigator.pushReplacementNamed(context, '/bienvenu');
      } else {
        Navigator.pushReplacementNamed(context, '/ecran_accueil');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFC107),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 120,
                width: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 25),
              Column(
                children: const [
                  Text(
                    'Armahin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 50,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'DRIVER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 50),
              Image.asset(
                'assets/images/decor.png',
                height: 60,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
