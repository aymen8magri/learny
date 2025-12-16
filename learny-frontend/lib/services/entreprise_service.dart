import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/entreprise.dart';
import '../config/api.dart';


Future<Entreprise> fetchEntreprise(String id) async {
  final response = await http.get(Uri.parse("${Api.baseUrl}/entreprises/$id"));

  if (response.statusCode == 200) {
    return Entreprise.fromJson(jsonDecode(response.body));
  } else {
    throw Exception("Impossible de récupérer l'entreprise");
  }
}
