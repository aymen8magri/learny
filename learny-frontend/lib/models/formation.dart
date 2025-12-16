import '../models/entreprise.dart';

class Formation {
  final String id;
  final String title;
  final String description;
  final DateTime dateDebut;
  final DateTime dateFin;
  final int nbPlaces;
  final int duration;
  final double price;
  final String? planning;
  final String? image;
  final String status;
  final Entreprise entreprise;



  Formation({
    required this.id,
    required this.title,
    required this.description,
    required this.dateDebut,
    required this.dateFin,
    required this.nbPlaces,
    required this.duration,
    required this.price,
    this.planning,
    this.image,
    this.status = 'En attente',
    required this.entreprise,

  });

  factory Formation.fromJson(Map<String, dynamic> json) {
    return Formation(
      id: json['_id'],
      title: json['title'],
      description: json['description'],
      dateDebut: DateTime.parse(json['dateDebut']), // ✅ Conversion string -> DateTime
      dateFin: DateTime.parse(json['dateFin']),     // ✅ Conversion string -> DateTime
      nbPlaces: json['nbPlaces'],
      duration: json['duration'],
      price: (json['price'] as num).toDouble(),
      planning: json['planning'],
      image: json['image'],
      status: json['status'],
      entreprise: Entreprise.fromJson(json['entreprise']),

    );
  }
}
