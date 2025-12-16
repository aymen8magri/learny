import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:learny/services/auth_service.dart';
import '../config/api.dart';
import '../models/formation.dart';
import '../models/formationStagiaire.dart';

class FormationStagiaireService {

  // Postuler à une formation
  Future<Map<String, dynamic>> postulerFormation({required String formationId}) async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('Utilisateur non authentifié. Token manquant.');
    }

    final url = Uri.parse("${Api.baseUrl}/formation-stagiaire/postuler");

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'formationId': formationId}),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur: ${response.statusCode}, ${response.body}');
    }
  }

  // Récupérer les formations postulées par le stagiaire
  Future<List<FormationStagiaire>> getMesFormations() async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('Utilisateur non authentifié. Token manquant.');
    }

    final url = Uri.parse("${Api.baseUrl}/formation-stagiaire/mes-formations");

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      // Convertir chaque item en FormationStagiaire
      return data.map((item) => FormationStagiaire.fromJson(item)).toList();
    } else {
      throw Exception('Erreur: ${response.statusCode}, ${response.body}');
    }
  }

}
