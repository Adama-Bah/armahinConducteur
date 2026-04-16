import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ⚙️ Fichier généré automatiquement par `flutterfire configure`
import 'firebase_options.dart';

// 📱 Tes imports d’écrans
import 'screens/ecran_demarrage.dart';
import 'screens/activer_emplacement.dart';
import 'screens/bienvenu.dart';
import 'screens/inscription.dart';
import 'screens/login.dart';
import 'screens/document_requis.dart';
import 'screens/mot_de_passe.dart';
import 'screens/mot_de_passe_oublie.dart';
import 'screens/verification_code_page.dart';
import 'screens/nouveau_motdepasse.dart';
import 'screens/parametre.dart';
import 'screens/evaluation.dart';
import 'screens/profile.dart';
import 'screens/modifier_profile.dart';
import 'screens/vehicule.dart';
import 'screens/liste_vehicule.dart';
import 'screens/vehicule_details.dart';
import 'screens/accueil.dart';
import 'screens/page_carte.dart';
import 'screens/en_ligne.dart';
import 'screens/resume_jour.dart';
import 'screens/dernier_course.dart';
import 'screens/demande_de_trajet.dart';
import 'screens/assage.dart';
import 'screens/demande.dart';
import 'screens/course_encore.dart';
import 'screens/accept_course.dart';
import 'screens/a_propos.dart';
import 'screens/politique_confi.dart';
import 'screens/condition.dart';
import 'screens/nous_contacter.dart';
import 'screens/moto.dart';

void main() async {
  // S'assurez que les widgets Flutter sont initialisés
  WidgetsFlutterBinding.ensureInitialized();
/*
  // 🟢 Initialisation Firebase (nécessaire avant tout accès Firebase)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );*/

  // 📦 Récupération de la session utilisateur
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool("isLoggedIn") ?? false;

  runApp(ArmahinConducteur(isLoggedIn: isLoggedIn));
}

class ArmahinConducteur extends StatelessWidget {
  final bool isLoggedIn;

  const ArmahinConducteur({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Armahin Driver',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
      ),
      // 🏁 Définition de la première page selon la connexion
      initialRoute: isLoggedIn ? '/accueil' : '/EcranDemarrage',
      routes: {
        '/EcranDemarrage': (context) => const EcranDemarrage(isFirstTime: true),
        '/activer_emplacement': (context) => const ActiverEmplacementScreen(),
        '/bienvenu': (context) => const WelcomeScreen(),
        '/mot_de_passe': (context) => const SetPasswordPage(),
        '/inscription': (context) => const InscriptionScreen(),
        '/login': (context) => const SignInPage(),
        '/document_requis': (context) => const PersonalDocumentPage(),
        '/mot_de_passe_oublie': (context) => const ForgotPasswordPage(),
        '/verification_code_page': (context) => const VerificationCodePage(),
        '/nouveau_motdepasse': (context) => const ResetPasswordPage(),
        '/parametre': (context) => const SettingsPage(),
        '/evaluation': (context) => const RatingsPage(),
        '/profile': (context) => const ProfilePage(),
        '/modifier_profile': (context) => const EditProfilePage(),
        '/vehicule': (context) => const MyVehiclePage(),
        '/liste_vehicule': (context) => const VehicleListPage(),
        '/vehicule_details': (context) => const VehicleDetailsPage(),
        '/accueil': (context) => const HomeMapPage(),
        '/page_carte': (context) => const MapOnlyPage(),
        '/en_ligne': (context) => const OnlinePage(),
        '/resume_jour': (context) => const DailySummaryPage(),
        '/dernier_course': (context) => const LastTripPage(),
        '/demande_de_trajet': (context) => const RideRequestPage(),
        '/assage': (context) => const PickupPage(),
        '/demande': (context) => const RequestPage(),
        '/course_encore': (context) => const OngoingTripPage(),
        '/a_propos': (context) => const AProposConducteur(),
        '/politique_confi': (context) => const PolitiqueConfidentialite(),
        '/condition': (context) => const ConditionsGenerales(),
        '/nous_contacter': (context) => const NousContacter(),
        '/moto': (context) => const MyMotoPage(),
      },
    );
  }
}
