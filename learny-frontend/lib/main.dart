import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/formations_screen.dart';
import 'screens/formationDetail_screen.dart';
import 'screens/mesFormations_screen.dart';
import 'screens/profile_screen.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting('fr_FR', null);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final Future<bool> isLoggedIn = checkLogin();

  static Future<bool> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token") != null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learny Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: FutureBuilder<bool>(
        future: isLoggedIn,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox();

          // Déjà connecté ? → Accueil
          if (snapshot.data!) return const HomeScreen();

          // Sinon → Login
          return LoginScreen();
        },
      ),
      routes: {
        "/login": (context) => LoginScreen(),
        "/signup": (context) => const SignupScreen(),
        "/home": (context) => const HomeScreen(),
        "/formations": (context) => const FormationsScreen(),
        "/profile": (context) => const ProfileScreen(),
        '/formation_detail': (context) => const FormationDetailScreen(),
        '/mes_formations': (context) => const MesFormationsScreen(),
      },
    );
  }
}
