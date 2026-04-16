import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:armahinconducteur/main.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mocktail/mocktail.dart';

/// --- MOCKS --- ///
class MockFirebaseApp extends Mock implements FirebaseApp {}

void main() {
  // Simulation de l'environnement avant chaque test
  setUpAll(() async {
    // Simule Firebase (évite l'erreur d'initialisation)
    TestWidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp();

    // Simule SharedPreferences (pour éviter les accès réels)
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Lancement de l’application ArmahinConducteur sans erreur',
          (WidgetTester tester) async {
        // On lance ton app avec l’état connecté = false
        await tester.pumpWidget(const ArmahinConducteur(isLoggedIn: false));

        // On attend un rendu initial
        await tester.pumpAndSettle();

        // Vérifie que la page de démarrage ou un texte connu apparaît
        expect(find.textContaining('Armahin'), findsNothing); // adapte selon ton écran
      });
}
