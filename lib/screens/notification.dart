import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NotificationsPage extends StatefulWidget {
  final int conducteurId;

  const NotificationsPage({super.key, required this.conducteurId});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> notifications = [];
  bool isLoading = true;
  final String _baseUrl = 'http://192.168.1.171:8081';

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  // Fonction pour récupérer les notifications
  Future<void> fetchNotifications() async {
    try {
      final url = Uri.parse('$_baseUrl/api/notifications/conducteur/${widget.conducteurId}');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          notifications = List<Map<String, dynamic>>.from(data);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        throw Exception("Erreur lors du chargement des notifications");
      }
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint('❌ Erreur de connexion : $e');
    }
  }

  // ⭐ NOUVELLE FONCTION : Marquer la notification comme lue (PUT /lu)
  Future<void> markNotificationAsRead(int notificationId, int index) async {
    // Utilise l'endpoint /lu comme corrigé dans le backend Spring
    final url = Uri.parse('$_baseUrl/api/notifications/$notificationId/lu');

    try {
      final response = await http.put(url);

      if (response.statusCode == 200) {
        debugPrint("✅ Notification $notificationId marquée comme lue.");

        // Mettre à jour localement l'état de l'interface utilisateur
        // pour retirer le statut 'NON_LU' si l'API a réussi.
        setState(() {
          if (index >= 0 && index < notifications.length) {
            notifications[index]['statut'] = 'LU';
          }
        });
      } else {
        debugPrint("❌ Échec de la mise à jour du statut de notification (Code: ${response.statusCode})");
      }
    } catch (e) {
      debugPrint("❌ Erreur de requête pour marquer comme lu: $e");
    }
  }

  void supprimerNotification(int index) {
    setState(() {
      notifications.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification supprimée'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        title: const Text(
          "Notifications",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : notifications.isEmpty
          ? const Center(
        child: Text(
          "Aucune notification pour le moment 💤",
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      )
          : RefreshIndicator(
        onRefresh: fetchNotifications,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: notifications.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final n = notifications[index];
            final bool isUnread = n["statut"] == "NON_LU";
            final notificationId = n["idNotification"];

            return GestureDetector( // ⭐ INTÉGRATION DU GESTURE DETECTOR
              onTap: () {
                if (isUnread && notificationId != null) {
                  // Marquer la notification comme lue lorsqu'elle est tapée
                  markNotificationAsRead(notificationId, index);
                }

                // AJOUT DE LA LOGIQUE DE NAVIGATION ICI (Ex: vers la page de course)
                // if (n["type"] == "DEMANDE_COURSE") {
                //   Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailPage(data: n)));
                // }
              },
              child: Dismissible(
                key: Key(n["idNotification"].toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child:
                  const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => supprimerNotification(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.07),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                    border: Border.all(
                      color: isUnread
                          ? Colors.orangeAccent.withOpacity(0.6)
                          : Colors.transparent,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: isUnread
                              ? Colors.orangeAccent
                              : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          isUnread
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n["type"] ?? "Notification",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              n["contenu"] ??
                                  "Aucun contenu disponible",
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  n["dateHeure"]
                                      ?.replaceAll('T', ' ') ??
                                      "",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (isUnread)
                        const Padding(
                          padding: EdgeInsets.only(left: 8.0, top: 6),
                          child: Icon(Icons.circle,
                              color: Colors.orangeAccent, size: 10),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}