import 'dart:convert';
import 'package:http/http.dart' as http;

class NotificationApiService {
  final String _baseUrl = "http://192.168.1.171:8081";

  Future<int> sendNotificationToDriver({
    required int driverId,
    required String type,
    required String contenuMessage,
  }) async {
    final url = Uri.parse('$_baseUrl/api/notifications');

    print("➡️ Envoi de notification à $url");
    print("➡️ Payload : ${{
      'conducteurId': driverId,
      'type': type,
      'contenu': contenuMessage,
    }}");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'conducteurId': driverId,
          'type': type,
          'contenu': contenuMessage,
        }),
      );

      print("⬅️ Status code: ${response.statusCode}");
      print("⬅️ Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        print("✅ Notification envoyée : ${data['notificationId']}");

        return data['notificationId'];
      } else {
        throw Exception("❌ Erreur serveur : ${response.body}");
      }
    } catch (e) {
      print("❌ Erreur de requête : $e");
      rethrow;
    }
  }
}
