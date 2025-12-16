import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:learny/services/auth_service.dart'; // Pour utiliser getAuthCookie()
import '../config/api.dart';
import '../models/formation.dart';

class FormationService {

  // ---------------------------------
  // VOIR TOUTES LES FORMATIONS (CORRIGÉ)
  // ---------------------------------
  Future<List<Formation>> getAllFormations() async {
    final token = await AuthService.getToken();
    if (token == null) {
      throw Exception('Utilisateur non authentifié. Token manquant.');
    }

    final url = Uri.parse('${Api.baseUrl}/formations/');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        return responseData.map((json) => Formation.fromJson(json)).toList();
      } else {
        throw Exception('Échec du chargement des formations. Statut : ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des formations: ${e.toString()}');
    }
  }


  // ---------------------------------
  // VOIR UNE FORMATION PAR SON ID (déjà correct)
  // ---------------------------------
  Future<Formation> getFormationById(String formationId) async {
    final cookie = await AuthService.getAuthCookie();
    if (cookie == null) {
      throw Exception('Utilisateur non authentifié. Cookie manquant.');
    }

    final url = Uri.parse('${Api.baseUrl}/formations/getFormationById/$formationId');

    try {
      final response = await http.get(
        url,
        headers: {
          'Cookie': cookie,
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return Formation.fromJson(responseData);
      } else {
        throw Exception('Échec du chargement de la formation. Statut : ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération de la formation: ${e.toString()}');
    }
  }

  // ---------------------------------
  // VOIR LES FORMATIONS D'UNE ENTREPRISE (déjà correct)
  // ---------------------------------
  Future<List<Formation>> getFormationsByEntreprise(String entrepriseId) async {
    final cookie = await AuthService.getAuthCookie();
    if (cookie == null) {
      throw Exception('Utilisateur non authentifié. Cookie manquant.');
    }

    final url = Uri.parse('${Api.baseUrl}/formations/entreprise/$entrepriseId');

    try {
      final response = await http.get(
        url,
        headers: {
          'Cookie': cookie,
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        return responseData.map((json) => Formation.fromJson(json)).toList();
      } else {
        throw Exception('Échec du chargement des formations de l\'entreprise. Statut : ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des formations de l\'entreprise: ${e.toString()}');
    }
  }
}
