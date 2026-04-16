import 'package:armahinconducteur/screens/resume.dart';
import 'package:flutter/material.dart';

class GainPage extends StatefulWidget {
  const GainPage({super.key});

  @override
  State<GainPage> createState() => _GainPageState();
}

class _GainPageState extends State<GainPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2C2F48), // fond sombre
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ✅ PageView (pour défiler entre les cartes)
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              children: [
                // === PAGE 1 : Résumé du jour ===
                _buildCard(
                  montant: "1 547 500 GNF",
                  date: "AUJOURD'HUI, 7 Mai 2019",
                  trajets: "08 trajets complétés",
                ),
                // === PAGE 2 : Résumé de la semaine ===
                _buildCard(
                  montant: "10 453 000 GNF",
                  date: "CETTE SEMAINE",
                  trajets: "52 trajets complétés",
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ✅ Indicateurs de pages (les petits points)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(2, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 12 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index
                      ? Colors.orange
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ✅ Widget réutilisable pour les cartes
  Widget _buildCard({
    required String montant,
    required String date,
    required String trajets,
  }) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              montant,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              date,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              trajets,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () {
                // ✅ Redirection vers SummaryPage
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SummaryPage(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange,
                side: const BorderSide(color: Colors.orange),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              ),
              child: const Text(
                "VOIR LE RÉSUMÉ",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
