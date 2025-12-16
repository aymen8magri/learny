import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api.dart';

class AuthService {

  // La clé que nous utilisons pour stocker le cookie.
  // Il est plus propre de la définir comme une constante.
  static const String _cookieKey = 'jwt';

  // -------------------------
  // LOGIN
  // -------------------------
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse("${Api.baseUrl}/api/login");
    developer.log('Tentative de connexion à: $url');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({"email": email, "password": password, "source": "api"}),
      );

      // ==========================================================
      // ===               LOGS POUR LE DÉBOGAGE                ===
      // ==========================================================
      developer.log('Réponse du serveur reçue avec le statut: ${response.statusCode}');

      // On affiche TOUS les en-têtes reçus pour voir s'il y a bien 'set-cookie'
      developer.log('En-têtes de la réponse: ${response.headers}');
      // ==========================================================

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        developer.log('Login réussi (statut 200). Traitement des données...');
        final prefs = await SharedPreferences.getInstance();

        final String? rawCookie = response.headers['set-cookie'];

        if (rawCookie != null) {
          developer.log('🎉 Cookie trouvé ! Contenu brut: $rawCookie');
          final String cookieValue = rawCookie.split(';')[0];
          await prefs.setString(_cookieKey, cookieValue);
          developer.log('Cookie sauvegardé dans SharedPreferences sous la clé "$_cookieKey" avec la valeur: $cookieValue');
        } else {
          // Ce message est celui que vous devriez voir dans la console.
          developer.log('‼️ ERREUR CRITIQUE: Cookie non trouvé dans les en-têtes de la réponse ! Le backend ne l\'envoie pas.');
        }

        await prefs.setString("token", data["token"]);
        await prefs.setString("user", jsonEncode(data["user"]));

        return data;
      } else {
        developer.log('Échec du login avec statut ${response.statusCode}. Message: ${data["message"]}');
        throw Exception(data["message"] ?? "Email ou mot de passe incorrect");
      }
    } catch (e) {
      developer.log('Exception capturée dans le service de login: ${e.toString()}');
      throw Exception("Impossible de se connecter. Vérifiez votre connexion ou la réponse du serveur.");
    }
  }
  // ... (signup reste inchangé)
  static Future<bool> signup(String first, String last, String email, String password) async {
    // ... votre code de signup est correct
    final url = Uri.parse("${Api.baseUrl}/api/signup");
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json; charset=UTF-8"},
        body: jsonEncode({
          "firstName": first,
          "lastName": last,
          "email": email,
          "password": password,
          "source": "api"
        }),
      );
      if (response.statusCode == 201) return true;
      final data = jsonDecode(response.body);
      throw Exception(data["message"] ?? "Erreur lors de l'inscription");
    } catch(e) {
      throw Exception("Impossible de s'inscrire. Vérifiez votre connexion ou la réponse du serveur.");
    }
  }


  // -------------------------
  // RÉCUPÉRER LE COOKIE (CORRIGÉ)
  // -------------------------
  static Future<String?> getAuthCookie() async {
    final prefs = await SharedPreferences.getInstance();
    final cookie = prefs.getString(_cookieKey);
    // Log pour voir si on récupère bien le cookie
    if (cookie != null) {
      developer.log('Cookie récupéré depuis SharedPreferences: $cookie');
    } else {
      developer.log('Tentative de récupération du cookie, mais rien n\'a été trouvé sous la clé "$_cookieKey".');
    }
    return cookie;
  }

  // -------------------------
  // IS LOGGED IN (CORRIGÉ)
  // -------------------------
  static Future<bool> isLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // On vérifie la présence du bon cookie.
    return prefs.containsKey(_cookieKey);
  }

  // ... Les autres méthodes (getToken, getUser, logout) sont correctes ...
  // GET TOKEN STOCKÉ
  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  // GET USER STOCKÉ
  static Future<Map<String, dynamic>?> getUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString("user");
    if (userData == null) return null;
    return jsonDecode(userData) as Map<String, dynamic>;
  }

  // LOGOUT
  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
