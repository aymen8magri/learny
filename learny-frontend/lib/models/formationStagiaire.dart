import 'package:learny/models/formation.dart';

class FormationStagiaire {
  final String id;
  final String stagiaire;
  final String etatInscription;
  final DateTime datePostulation;
  final Formation formation;

  FormationStagiaire({
    required this.id,
    required this.stagiaire,
    required this.etatInscription,
    required this.datePostulation,
    required this.formation,
  });

  factory FormationStagiaire.fromJson(Map<String, dynamic> json) {
    return FormationStagiaire(
      id: json['_id'],
      stagiaire: json['stagiaire'],
      etatInscription: json['etatInscription'],
      datePostulation: DateTime.parse(json['datePostulation']),
      formation: Formation.fromJson({
        ...json['formation'],
        'entreprise': json['formation']['entreprise'] is String
            ? {'id': json['formation']['entreprise'], 'name': ''}
            : json['formation']['entreprise'],
      }),

    );
  }
}
