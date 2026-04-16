import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'accueil.dart';


class EndCoursePage extends StatefulWidget {
  const EndCoursePage({super.key});

  @override
  State<EndCoursePage> createState() => _EndCoursePageState();
}

class _EndCoursePageState extends State<EndCoursePage> {
  late GoogleMapController _mapController;

  final LatLng departPos = const LatLng(14.6937, -17.4441); // Dakar plateau
  final LatLng arriveePos = const LatLng(14.7167, -17.4677); // Ngor

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// --- Google Map ---
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: departPos,
              zoom: 13,
            ),
            onMapCreated: (controller) => _mapController = controller,
            markers: {
              Marker(
                markerId: const MarkerId("depart"),
                position: departPos,
                infoWindow: const InfoWindow(title: "Départ"),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
              ),
              Marker(
                markerId: const MarkerId("arrivee"),
                position: arriveePos,
                infoWindow: const InfoWindow(title: "Arrivée"),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
              ),
            },
            myLocationEnabled: false,
            zoomControlsEnabled: true,
          ),

          /// --- Détails + bouton en bas ---
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      "Détails de la course",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                  _infoRow(Icons.location_on, "Départ :", "Médina, Rue3"),
                  _infoRow(Icons.flag, "Destination :", "Fann-Point E-Amitié"),
                  _infoRow(Icons.person, "Client :", "Adama Djan Bah"),
                  _infoRow(Icons.timer, "Durée :", "6 min"),
                  _infoRow(Icons.attach_money, "Prix :", "9500 FG"),
                  const SizedBox(height: 16),

                  /// --- Bouton Terminer ---
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    icon: const Icon(Icons.stop_circle_outlined, color: Colors.white),
                    label: const Text(
                      "TERMINER LA COURSE",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () => _showEndDialog(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// --- Ligne info (icône + titre + valeur) ---
  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// --- Boîte de confirmation ---
  void _showEndDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Terminer la course"),
        content: const Text("Êtes-vous sûr de vouloir terminer la course ?"),
        actions: [
          TextButton(
            child: const Text("Annuler"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text("Oui, terminer"),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Course terminée ✅"),
                  backgroundColor: Colors.amber,
                ),
              );

              // ✅ Redirection vers la page d'accueil
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeMapPage()),
                    (route) => false, // Efface l’historique pour éviter le retour arrière
              );
            },
          ),
        ],
      ),
    );
  }
}
