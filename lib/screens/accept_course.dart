import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'demarrer_course.dart';
// import 'trajet_model.dart';


class TrajetRequestData {
  final int idTrajet;
  final int idNotification;
  final String pointDepart;
  final String pointArrive;
  final double latitudeDepart;
  final double longitudeDepart;
  final double latitudeArrivee;
  final double longitudeArrivee;
  final String distanceKm;
  final String prixEstime;

  TrajetRequestData({
    required this.idTrajet,
    required this.idNotification,
    required this.pointDepart,
    required this.pointArrive,
    required this.latitudeDepart,
    required this.longitudeDepart,
    required this.latitudeArrivee,
    required this.longitudeArrivee,
    required this.distanceKm,
    required this.prixEstime,
  });
}

class CourseRequestPage extends StatefulWidget {
  // ⭐️ 1. Rendre le widget dynamique
  final TrajetRequestData courseData;

  const CourseRequestPage({super.key, required this.courseData});

  @override
  State<CourseRequestPage> createState() => _CourseRequestPageState();
}

class _CourseRequestPageState extends State<CourseRequestPage> {
  late GoogleMapController _mapController;
  final Set<Polyline> _polylines = {};
  final Set<Marker> _markers = {};

  final String _baseUrl = "http://172.20.10.2:8081";

  // ⭐️ 2. Coordonnées dynamiques
  late LatLng departPos;
  late LatLng arriveePos;

  @override
  void initState() {
    super.initState();

    // Initialisation dynamique
    departPos = LatLng(widget.courseData.latitudeDepart, widget.courseData.longitudeDepart);
    arriveePos = LatLng(widget.courseData.latitudeArrivee, widget.courseData.longitudeArrivee);

    _markNotificationAsRead(); // ⭐️ Marquer la notification comme lue
    _setMarkers();
    _traceItineraire();
  }

  /// --- API : Marquer la notification comme lue ---
  Future<void> _markNotificationAsRead() async {
    final url = Uri.parse('$_baseUrl/api/notifications/${widget.courseData.idNotification}/read');
    try {
      final response = await http.put(url);
      if (response.statusCode == 200) {
        print("✅ Notification ${widget.courseData.idNotification} marquée comme lue.");
      } else {
        print("❌ Échec de la mise à jour du statut de notification: ${response.body}");
      }
    } catch (e) {
      print("❌ Erreur de requête pour marquer comme lu: $e");
    }
  }

  /// --- API : Gérer la décision du conducteur (Accepter/Refuser) ---
  Future<void> _handleCourseDecision({required String newStatut}) async {
    final url = Uri.parse('$_baseUrl/api/trajets/${widget.courseData.idTrajet}/statut');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'statut': newStatut, // 'CONFIRME' ou 'REFUSE'
        }),
      );

      if (response.statusCode == 200) {
        print("✅ Statut du trajet ${widget.courseData.idTrajet} mis à jour à $newStatut.");

        // ⭐️ Après succès, naviguer ou revenir à l'accueil
        if (newStatut == 'CONFIRME') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Course acceptée ✅"), backgroundColor: Colors.green),
          );
          Future.delayed(const Duration(milliseconds: 800), () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const StartCoursePage()),
            );
          });
        } else { // Refusé
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Course refusée ❌"), backgroundColor: Colors.red),
          );
          // Retour à la page d'accueil (ou dashboard du conducteur)
          Navigator.pop(context);
        }

      } else {
        throw Exception("❌ Échec de mise à jour du statut du trajet : ${response.body}");
      }
    } catch (e) {
      print("❌ Erreur lors de la décision du trajet: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur serveur : ${e.toString()}")),
      );
    }
  }

  /// --- Ajoute les marqueurs dynamiques ---
  void _setMarkers() {
    _markers.addAll([
      Marker(
        markerId: const MarkerId("depart"),
        position: departPos,
        infoWindow: InfoWindow(title: "Départ - ${widget.courseData.pointDepart}"),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
      ),
      Marker(
        markerId: const MarkerId("arrivee"),
        position: arriveePos,
        infoWindow: InfoWindow(title: "Arrivée - ${widget.courseData.pointArrive}"),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    ]);
  }

  /// --- Trace l'itinéraire dynamique ---
  void _traceItineraire() {
    _polylines.add(
      Polyline(
        polylineId: const PolylineId("itineraire"),
        points: [departPos, arriveePos],
        color: Colors.blue,
        width: 5,
      ),
    );
  }

  /// --- Animation automatique de la caméra ---
  void _fitCamera() async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Simplification pour déterminer les limites
    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(
        departPos.latitude < arriveePos.latitude ? departPos.latitude : arriveePos.latitude,
        departPos.longitude < arriveePos.longitude ? departPos.longitude : arriveePos.longitude,
      ),
      northeast: LatLng(
        departPos.latitude > arriveePos.latitude ? departPos.latitude : arriveePos.latitude,
        departPos.longitude > arriveePos.longitude ? departPos.longitude : arriveePos.longitude,
      ),
    );

    // Ajustement pour centrer la carte sans les barres d'outils
    _mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 60));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// --- Google Map ---
          GoogleMap(
            initialCameraPosition: CameraPosition(target: departPos, zoom: 13),
            onMapCreated: (controller) {
              _mapController = controller;
              _fitCamera();
            },
            markers: _markers,
            polylines: _polylines,
            zoomControlsEnabled: true,
            myLocationEnabled: false,
          ),

          /// --- Bouton "Pas intéressé" (Refuser la course) ---
          Positioned(
            top: 40,
            left: 16,
            child: GestureDetector(
              onTap: () => _handleCourseDecision(newStatut: 'REFUSE'), // ⭐️ Appel API Refus
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Text(
                  "Pas intéressé",
                  style: TextStyle(color: Colors.black87),
                ),
              ),
            ),
          ),

          /// --- Panneau du bas ---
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
                children: [
                  const Text(
                    "Course à proximité 🚗",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Départ : ${widget.courseData.pointDepart}"), // ⭐️ Dynamique
                      Text("Destination : ${widget.courseData.pointArrive}"), // ⭐️ Dynamique
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Distance : ${widget.courseData.distanceKm} km"), // ⭐️ Dynamique
                      Text("Prix : ${widget.courseData.prixEstime}"), // ⭐️ Dynamique
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () => _handleCourseDecision(newStatut: 'CONFIRME'), // ⭐️ Appel API Accepter
                    child: const Text(
                      "Accepter la course",
                      style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}