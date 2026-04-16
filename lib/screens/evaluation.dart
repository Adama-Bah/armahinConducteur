import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class RatingsPage extends StatelessWidget {
  const RatingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Évaluations",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score général + total trajets
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Note moyenne
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "4.5",
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          Icon(Icons.star, color: Colors.amber, size: 20),
                          Icon(Icons.star_half, color: Colors.amber, size: 20),
                        ],
                      ),
                      SizedBox(height: 5),
                      Text(
                        "1415 utilisateurs",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),

                  // Graphique circulaire (trajets totaux)
                  CircularPercentIndicator(
                    radius: 50.0,
                    lineWidth: 8.0,
                    percent: 0.8, // 80%
                    center: Text(
                      "2547\nTrajets",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    progressColor: Colors.indigo,
                    backgroundColor: Colors.grey.shade200,
                    circularStrokeCap: CircularStrokeCap.round,
                  ),
                ],
              ),
            ),

            // Séparateur
            Container(
              color: Colors.grey.shade200,
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              child: const Text(
                "FÉV 2019",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ),

            // Liste des avis
            _buildReview("Votre service est excellent. Mon expérience a été incroyable.", 5),
            _buildReview("Très bon service, je suis satisfait de mon trajet.", 4),
            _buildReview("Bonne expérience dans l’ensemble.", 4),
            _buildReview("Correct mais peut être amélioré.", 3),
          ],
        ),
      ),
    );
  }

  Widget _buildReview(String comment, int stars) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(
              5,
                  (index) => Icon(
                index < stars ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            comment,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
          const Divider(height: 20),
        ],
      ),
    );
  }
}
