import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'demarrer_course.dart';
import 'gain.dart';
import 'notification.dart';
import 'parametre.dart';
import 'portefeuille.dart';
import 'resume.dart';
import 'revenus.dart';
import 'trouver_voyage.dart';

// --- Modèle pour la Demande de Course ---
class RideRequest {
  final String pickupName;
  final LatLng pickupCoords;
  final String dropoffName;
  final LatLng dropoffCoords;
  final int estimatedPriceGNF;
  final DateTime requestTime;
  final int? idTrajet;

  RideRequest({
    required this.pickupName,
    required this.pickupCoords,
    required this.dropoffName,
    required this.dropoffCoords,
    required this.estimatedPriceGNF,
    required this.requestTime,
    this.idTrajet,
  });
}
// --------------------------------------------------

// NOTE: Ajout du paramètre `ouvertViaNotification`
// Quand on ouvres la page depuis la notification, on pousse la page ainsi :
// Navigator.push(context, MaterialPageRoute(builder: (_) => HomeMapPage(ouvertViaNotification: true)));
class HomeMapPage extends StatefulWidget {
  final bool ouvertViaNotification;
  const HomeMapPage({Key? key, this.ouvertViaNotification = false}) : super(key: key);

  @override
  State<HomeMapPage> createState() => _HomeMapPageState();
}

class _HomeMapPageState extends State<HomeMapPage> {
  bool _isOnline = false;
  bool _isExpanded = false;
  final DraggableScrollableController _draggableController =
  DraggableScrollableController();

  late GoogleMapController mapController;
  static const LatLng _initialPosition = LatLng(14.7167, -17.4677); // Dakar
  final CameraPosition _initialCameraPosition =
  const CameraPosition(target: LatLng(14.7167, -17.4677), zoom: 12);

  Timer? _positionTimer;
  int? conducteurId;


  final String baseUrl = "http://172.20.10.2:8081";

  // --- ÉTATS POUR LA COURSE ---
  RideRequest? _activeRideRequest;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  bool _isRideRequestPending = false;
  RideRequest? _pendingRideDetails;
  // ---------------------------

  // --- ÉTATS POUR LE TRAJET EN ATTENTE PERSISTANT ---
  bool _showClientInfo = false;
  Map<String, String> departArriveInfo = {};
  int? _pendingTrajetId;
  // --------------------------------------------------------

  // Flag qui indique que la page a été ouverte via la notification (ou via le paramètre)
  bool _openedViaNotification = false;

  @override
  void initState() {
    super.initState();
    _openedViaNotification = widget.ouvertViaNotification;
    _loadConducteurId();
    _chargerPositionActuelle();

    // Écoute FCM
    _listenFCM();

    // Si on est ouvert via notification, on veut forcer la vérification et l'affichage
    if (_openedViaNotification) {
      // Delay léger pour laisser l'UI se construire
      Future.microtask(() => _verifierTrajetEnAttente());
    } else {
      _verifierTrajetEnAttente();
    }
  }

  void _chargerPositionActuelle() {
    _goToCurrentLocation();
  }

  void _listenFCM() {
    FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
      if (!mounted) return;
      if (msg.data.containsKey("trajetId")) {
        // Nouvelle course -> charger les détails actifs
        _loadActiveTripFromBackend();
      }
    });

    // quand l'utilisateur ouvre l'app via la notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (!mounted) return;
      if (message.data.containsKey("trajetId")) {
        // marquer que la page a été ouverte via notification et forcer la vérif
        setState(() {
          _openedViaNotification = true;
        });
        _loadActiveTripFromBackend();
        _verifierTrajetEnAttente();
      }
    });
  }

  // --- Simulation de réception de Notification (Simulation générique) ---
  void _simulateNewRideRequest({
    required String pickupName,
    required double pickupLat,
    required double pickupLng,
    required String dropoffName,
    required double dropoffLat,
    required double dropoffLng,
    required int estimatedPrice,
    int? trajetId,
  }) {
    if (!mounted || _activeRideRequest != null || _isRideRequestPending) return;

    final newRequest = RideRequest(
      pickupName: pickupName,
      pickupCoords: LatLng(pickupLat, pickupLng),
      dropoffName: dropoffName,
      dropoffCoords: LatLng(dropoffLat, dropoffLng),
      estimatedPriceGNF: estimatedPrice,
      requestTime: DateTime.now(),
      idTrajet: trajetId,
    );

    setState(() {
      _isRideRequestPending = true;
      _pendingRideDetails = newRequest;
    });
  }

  // --- Affiche la demande de course en attente (Utilise l'objet stocké) ---
  void _displayPendingRideRequest() {
    if (!mounted || !_isRideRequestPending || _pendingRideDetails == null) return;

    // Réinitialise l'affichage en attente persistant si une nouvelle notification arrive
    _showClientInfo = false;
    _pendingTrajetId = null;

    setState(() {
      _activeRideRequest = _pendingRideDetails;
      _isRideRequestPending = false;
      _pendingRideDetails = null;
      // On force le mode notification pour l'affichage de la nouvelle demande
      _openedViaNotification = true;

      _updateMapForRideRequest(_activeRideRequest!);
    });
  }

  Future<void> _loadActiveTripFromBackend() async {
    if (conducteurId == null) return;

    final url = Uri.parse("$baseUrl/api/trajets/actif/$conducteurId");
    try {
      final response = await http.get(url);

      if (response.statusCode == 200 && mounted && response.body.isNotEmpty && response.body != "null") {
        final data = jsonDecode(response.body);

        final ride = RideRequest(
          pickupName: data["pointDepart"] ?? "Client",
          pickupCoords: LatLng(data["latitudeDepart"], data["longitudeDepart"]),
          dropoffName: data["pointArrive"] ?? "Destination inconnue",
          dropoffCoords: LatLng(data["latitudeArrivee"], data["longitudeArrivee"]),
          estimatedPriceGNF: data["prixEstime"] ?? 0,
          requestTime: DateTime.now(),
          idTrajet: data["idTrajet"],
        );

        setState(() {
          _pendingRideDetails = ride;
          _isRideRequestPending = true;
        });

        _displayPendingRideRequest();
      }
    } catch (e) {
      debugPrint("Erreur chargement trajet actif: $e");
    }
  }

  // --- Mise à jour de la carte avec les marqueurs et l'itinéraire ---
  void _updateMapForRideRequest(RideRequest request) {
    if (!mounted) return;

    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('pickup'),
          position: request.pickupCoords,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(title: 'Client', snippet: request.pickupName),
        ),
        Marker(
          markerId: const MarkerId('dropoff'),
          position: request.dropoffCoords,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(title: 'Destination', snippet: request.dropoffName),
        ),
      };

      _polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [request.pickupCoords, request.dropoffCoords],
          color: Colors.blue,
          width: 5,
        ),
      };
    });

    LatLngBounds bounds = _boundsFromLatLngList([request.pickupCoords, request.dropoffCoords]);
    mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  LatLngBounds _boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;
    for (LatLng latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1!) x1 = latLng.latitude;
        if (latLng.latitude < x0!) x0 = latLng.latitude;
        if (latLng.longitude > y1!) y1 = latLng.longitude;
        if (latLng.longitude < y0!) y0 = latLng.longitude;
      }
    }
    return LatLngBounds(northeast: LatLng(x1!, y1!), southwest: LatLng(x0!, y0!));
  }

  Future<void> _loadConducteurId() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      conducteurId = prefs.getInt('conducteur_id');
    });
  }

  @override
  void dispose() {
    _draggableController.dispose();
    _positionTimer?.cancel();
    super.dispose();
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Les services de localisation sont désactivés.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permission de localisation refusée.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Les permissions sont définitivement refusées.');
    }

    return await Geolocator.getCurrentPosition();
  }

  void _goToCurrentLocation() async {
    try {
      Position position = await _determinePosition();
      mapController.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 14,
          ),
        ),
      );

      // Réinitialise _openedViaNotification ici
      if (_activeRideRequest != null || _showClientInfo || _openedViaNotification) {
        // Nettoie l'affichage en cas de retour à la position actuelle
        setState(() {
          _activeRideRequest = null;
          _showClientInfo = false;
          _pendingTrajetId = null;
          _markers = {};
          _polylines = {};
          _openedViaNotification = false; // Réinitialisation du flag de notification
        });
      }
    } catch (e) {
      debugPrint("Erreur localisation : $e");
    }
  }

  void _toggleSheet() {
    final target = _isExpanded ? 0.12 : 0.45;
    _draggableController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    if (!mounted) return;
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _goToCurrentLocation();
  }

  Future<void> _updateStatutBackend(bool enLigne) async {
    final prefs = await SharedPreferences.getInstance();
    final conducteurId = prefs.getInt('conducteur_id');

    if (conducteurId == null) {
      debugPrint("❌ Aucun conducteur_id trouvé dans SharedPreferences");
      return;
    }

    final statut = enLigne ? "EN_LIGNE" : "HORS_LIGNE";

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/conducteurs/position/$conducteurId'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "latitude": 0.0,
          "longitude": 0.0,
          "statut": statut,
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ Statut mis à jour : $statut");
      } else {
        debugPrint("⚠️ Erreur mise à jour statut : ${response.body}");
      }
    } catch (e) {
      debugPrint("🚨 Erreur réseau : $e");
    }
  }

  void _startSendingPosition() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      try {
        Position position = await Geolocator.getCurrentPosition();
        final prefs = await SharedPreferences.getInstance();
        final conducteurId = prefs.getInt('conducteur_id');
        if (conducteurId == null) return;

        final response = await http.put(
          Uri.parse('$baseUrl/api/conducteurs/position/$conducteurId'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "latitude": position.latitude,
            "longitude": position.longitude,
            "statut": "EN_LIGNE"
          }),
        );

        if (response.statusCode == 200) {
          debugPrint(
              "📍 Position envoyée : ${position.latitude}, ${position.longitude}");
        } else {
          debugPrint("⚠️ Erreur backend : ${response.body}");
        }
      } catch (e) {
        debugPrint("Erreur envoi position : $e");
      }
    });
  }

  void _toggleOnline() async {
    if (!mounted) return;
    setState(() {
      _isOnline = !_isOnline;
    });

    await _updateStatutBackend(_isOnline);

    if (_isOnline) {
      _startSendingPosition();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🟢 Vous êtes maintenant EN LIGNE")),
      );
    } else {
      _positionTimer?.cancel();
      await _updateStatutBackend(false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🔴 Vous êtes maintenant HORS LIGNE")),
      );
    }
  }

  // --- FONCTIONS D'AFFICHAGE DU TRAJET EN ATTENTE (Utilisé par _verifierTrajetEn Attente) ---
  void _addClientMarker(double lat, double lng, String name) {
    _markers.add(
      Marker(
        markerId: const MarkerId('client_pickup'),
        position: LatLng(lat, lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(title: 'Client', snippet: name),
      ),
    );
  }

  void _addDestinationMarker(double lat, double lng, String name) {
    _markers.add(
      Marker(
        markerId: const MarkerId('client_dropoff'),
        position: LatLng(lat, lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(title: 'Destination', snippet: name),
      ),
    );
  }

  void _drawRoute(double latDep, double lngDep, double latArr, double lngArr) {
    _polylines = {
      Polyline(
        polylineId: const PolylineId('pending_route'),
        points: [LatLng(latDep, lngDep), LatLng(latArr, lngArr)],
        color: Colors.blue,
        width: 5,
      ),
    };
  }

  void _animateCamera(double latDep, double lngDep, double latArr, double lngArr) {
    LatLngBounds bounds = _boundsFromLatLngList([
      LatLng(latDep, lngDep),
      LatLng(latArr, lngArr)
    ]);
    mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  // --- LOGIQUE DE VÉRIFICATION DU TRAJET EN ATTENTE (PERSISTANT) ---
  Future<void> _verifierTrajetEnAttente() async {
    await _loadConducteurId();
    int? conducteurId = this.conducteurId;

    if (conducteurId == null) return;

    final url = Uri.parse("$baseUrl/api/trajets/en-attente/$conducteurId");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200 && mounted && response.body.isNotEmpty && response.body != "null") {
        final data = jsonDecode(response.body);

        if (data != null) {
          final newDepartArriveInfo = {
            'pointDepart': data['pointDepart']?.toString() ?? "Départ inconnu",
            'pointArrive': data['pointArrive']?.toString() ?? "Destination inconnue",
            'latitudeDepart': data['latitudeDepart']?.toString() ?? '0.0',
            'longitudeDepart': data['longitudeDepart']?.toString() ?? '0.0',
            'latitudeArrivee': data['latitudeArrivee']?.toString() ?? '0.0',
            'longitudeArrivee': data['longitudeArrivee']?.toString() ?? '0.0',
          };

          double latDep = double.tryParse(newDepartArriveInfo['latitudeDepart']!) ?? 0.0;
          double lngDep = double.tryParse(newDepartArriveInfo['longitudeDepart']!) ?? 0.0;
          double latArr = double.tryParse(newDepartArriveInfo['latitudeArrivee']!) ?? 0.0;
          double lngArr = double.tryParse(newDepartArriveInfo['longitudeArrivee']!) ?? 0.0;

          setState(() {
            departArriveInfo = newDepartArriveInfo;
            _pendingTrajetId = data['idTrajet'];
            _showClientInfo = true;
            _activeRideRequest = null; // S'assurer que l'affichage de la notification est désactivé
            _markers = {};
            _polylines = {};
            // Si la vérification trouve un trajet, on active le mode notification
            if (_openedViaNotification == false) {
              _openedViaNotification = true;
            }
          });

          if (latDep != 0.0 && lngDep != 0.0 && latArr != 0.0 && lngArr != 0.0) {
            _addClientMarker(latDep, lngDep, newDepartArriveInfo['pointDepart']!);
            _addDestinationMarker(latArr, lngArr, newDepartArriveInfo['pointArrive']!);
            _drawRoute(latDep, lngDep, latArr, lngArr);

            if (mapController != null) {
              _animateCamera(latDep, lngDep, latArr, lngArr);
            }
          }
        }
      } else if (mounted) {
        setState(() {
          _showClientInfo = false;
          _pendingTrajetId = null;
          // Si aucun trajet, on désactive le mode notification
          _openedViaNotification = false;
        });
        debugPrint("Aucun trajet en attente trouvé.");
      }
    } catch (e) {
      debugPrint("Erreur récupération trajet: $e");
    }
  }

  // --- FONCTIONS DE GESTION DES ACTIONS (MAJ STATUT) ---
  Future<void> _updateTrajetStatus(int trajetId, String statut) async {
    if (!mounted) return;

    final url = Uri.parse('$baseUrl/api/trajets/$trajetId/statut');

    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "statut": statut,
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ Statut du trajet $trajetId mis à jour : $statut");
      } else {
        debugPrint("⚠️ Erreur mise à jour statut Trajet: ${response.body}");
      }
    } catch (e) {
      debugPrint("🚨 Erreur réseau mise à jour statut Trajet: $e");
    }

    // Quoiqu'il arrive, on réinitialise l'affichage après l'action
    _resetTripDisplay();
  }

  void _resetTripDisplay() {
    if (!mounted) return;
    setState(() {
      _activeRideRequest = null;
      _showClientInfo = false;
      _pendingTrajetId = null;
      _markers = {};
      _polylines = {};
      _openedViaNotification = false; // on réinitialise le mode notification
    });
    _goToCurrentLocation();
  }

  void _handleAcceptRide() {
    int? idToUpdate = _activeRideRequest?.idTrajet ?? _pendingTrajetId;
    if (idToUpdate != null) {
      _updateTrajetStatus(idToUpdate, "ACCEPTE");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Course acceptée! Démarrage de la navigation...")),
      );
    } else {
      _resetTripDisplay();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur: ID de trajet manquant.")),
      );
    }
  }

  void _handleDeclineRide() {
    int? idToUpdate = _activeRideRequest?.idTrajet ?? _pendingTrajetId;
    if (idToUpdate != null) {
      _updateTrajetStatus(idToUpdate, "REFUSE");
    }
    _resetTripDisplay();
  }
  // --------------------------------------------------

  // --- Widget de Carte d'Information Client (Affichage Image 2) ---
  Widget _buildClientInfoCard({
    required bool isRideActive,
    required String departName,
    required String arriveName,
  }) {
    // Si c'est une demande active, on affiche le prix estimé. Sinon, le solde habituel.
    String headerText = "154 750 GNF";

    if (isRideActive && _activeRideRequest != null) {
      headerText = "${_activeRideRequest!.estimatedPriceGNF} GNF";
    }

    return Positioned(
      // Positionnement de la carte sous le header de l'application
      top: 40,
      left: 0,
      right: 0,
      child: Column(
        children: [
          // Solde/Prix (Header)
          if (!isRideActive)
            Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const GainPage()));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Text(
                    headerText,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ),
            ),

          if (isRideActive) const SizedBox(height: 50),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),

          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasPendingNotification = _isRideRequestPending;
    final isRideActive = _activeRideRequest != null; // Contrôle si une nouvelle demande est active

    // LOGIQUE CLÉ : Le mode "Notification Ouverte" (capture d'écran) est actif si une demande
    // est active (_activeRideRequest) ou si un trajet est en attente (_showClientInfo)
    // ET qu'il y a des données de trajet à afficher.
    bool hasTripInfo = _pendingTrajetId != null || _activeRideRequest != null || departArriveInfo.isNotEmpty;
    bool afficherModeNotification = (_activeRideRequest != null || _showClientInfo) && hasTripInfo;


    return Scaffold(
      drawer: _buildDrawer(),
      body: Stack(
        children: [
          // --- Google Map (Arrière-plan) ---
          Positioned.fill(
            child: GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: _initialCameraPosition,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              markers: _markers,
              polylines: _polylines,
            ),
          ),

          // --- Boutons et infos qui restent visibles UNIQUEMENT sans demande de course active / en attente ---
          if (!afficherModeNotification) ...[
            // --- Bouton menu ---
            Positioned(
              top: 40,
              left: 18,
              child: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.black, size: 32),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ),

            // --- Solde (Affiché via _buildClientInfoCard si !isRideActive) ---
            if (!_showClientInfo)
              Positioned(
                top: 40,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const GainPage()));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: const Text(
                        "154 750 GNF",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // --- Profil / Notifications ---
            Positioned(
              top: 40,
              right: 18,
              child: GestureDetector(
                onTap: () async {
                  if (conducteurId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Conducteur non trouvé (pas connecté)")),
                    );
                    return;
                  }

                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          NotificationsPage(conducteurId: conducteurId!),
                    ),
                  );
                  _verifierTrajetEnAttente();
                },
                child: Stack(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundImage: AssetImage("assets/images/ada.jpg"),
                    ),
                    // Affichage de la pastille rouge si une notification est en attente
                    if (hasPendingNotification)
                      Positioned(
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            "!",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],

          // --- AFFICHAGE : Informations de Trajet (UNIQUE: Nouvelle demande OU Trajet en attente) ---
          // On n'affiche cette carte que si on n'est PAS en mode notification de la capture d'écran.
          if (!afficherModeNotification && (_showClientInfo || isRideActive))
            _buildClientInfoCard(
              isRideActive: isRideActive,
              departName: isRideActive
                  ? _activeRideRequest!.pickupName
                  : departArriveInfo['pointDepart'] ?? 'N/A',
              arriveName: isRideActive
                  ? _activeRideRequest!.dropoffName
                  : departArriveInfo['pointArrive'] ?? 'N/A',
            ),

          // --- Bouton GPS (toujours visible) ---
          Positioned(
            // On le remonte à 100 s'il y a le grand bouton vert en bas, sinon 120 (pour laisser la place au DraggableSheet initial)
            bottom: (afficherModeNotification ? 100 : 120),
            right: 18,
            child: FloatingActionButton(
              heroTag: 'gpsBtn',
              backgroundColor: Colors.white,
              onPressed: _goToCurrentLocation,
              child: const Icon(Icons.my_location, color: Colors.black),
            ),
          ),

          // --- Mode notification ouvert (Capture d'écran) ---
          if (afficherModeNotification) ...[
            // petit bouton "Pas intéressé" en haut
            Positioned(
              top: 80,
              left: 16,
              child: GestureDetector(
                onTap: _handleDeclineRide,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 6)],
                  ),
                  child: const Text(
                    "Pas intéressé",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
                  ),
                ),
              ),
            ),

            // Grand bouton vert "Accepter la course" en bas
            Positioned(
              bottom: 20,
              left: 16,
              right: 16,
              child: ElevatedButton(
                onPressed: () async {
                  if (_pendingTrajetId == null) return;

                  // 1. Mise à jour du statut
                  await _updateTrajetStatus(_pendingTrajetId!, "ACCEPTE");

                  // 2. Redirection vers StartCoursePage
                  if (!mounted) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StartCoursePage(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,         // ✅ couleur verte appliquée
                  padding: const EdgeInsets.symmetric(
                    vertical: 18,                        // même hauteur
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30), // mêmes coins arrondis
                  ),
                ),
                child: const Text(
                  "Accepter la course",
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            ),
          ],

          // --- Boutons Accepter/Refuser UNIQUEMENT si Demande Active (ancienne UI) ---
          // On les masque si le nouveau mode "Notification Ouverte" est actif
          if (isRideActive && !afficherModeNotification)
            Positioned(
              bottom: 20,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _handleDeclineRide,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        side: const BorderSide(color: Colors.black, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Pas intéressé", style: TextStyle(fontSize: 18, color: Colors.black)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleAcceptRide,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Accepter", style: TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),

          // --- Panneau inférieur conditionnel (Standard uniquement si pas de mode notification) ---
          if (!afficherModeNotification)
            _buildStandardDraggableSheet(context),
        ],
      ),
    );
  }

  // --- Panneau Draggable Standard (Code reçu dans la seconde partie) ---
  Widget _buildStandardDraggableSheet(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _draggableController,
      initialChildSize: 0.12,
      minChildSize: 0.09,
      maxChildSize: 0.45,
      snap: true,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
              ),
            ],
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              children: [
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _toggleSheet,
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          _isExpanded
                              ? Icons.keyboard_arrow_down
                              : Icons.keyboard_arrow_up,
                          size: 28,
                          color: Colors.grey.shade700,
                        ),
                        onPressed: _toggleSheet,
                      ),
                      GestureDetector(
                        onTap: _toggleOnline,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 125,
                          height: 40,
                          padding:
                          const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: _isOnline
                                ? Colors.green
                                : Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Center(
                                child: Text(
                                  _isOnline ? "En ligne" : "Hors ligne",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              AnimatedAlign(
                                duration:
                                const Duration(milliseconds: 300),
                                alignment: _isOnline
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 3,
                                        offset: Offset(0, 2),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // Contenu étendu
                if (_isExpanded)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: const [
                        Text(
                          "Options de menu rapide lorsque le panneau est étendu.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Menu Latéral (Drawer) (inchangé) ---
  Drawer _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF2C2F48)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: AssetImage("assets/images/ada.jpg"),
                ),
                SizedBox(height: 6),
                Text('Souleymane Diallo',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                SizedBox(height: 4),
                Text('★ 4.89',
                    style: TextStyle(color: Colors.amber, fontSize: 13)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text("Revenus"),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const EarningsPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text("Portefeuille"),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PortefeuillePage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Accueil"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text("Résumé"),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SummaryPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text("Notifications"),
            onTap: () {
              if (conducteurId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          NotificationsPage(conducteurId: conducteurId!)),
                ).then((_) {
                  _verifierTrajetEnAttente();
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                      Text("Impossible d’ouvrir : conducteur non trouvé")),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text("Paramètres"),
            onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Se déconnecter"),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}