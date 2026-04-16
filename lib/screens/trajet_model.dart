// trajet_model.dart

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