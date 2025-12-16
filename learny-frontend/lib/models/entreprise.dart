class Entreprise {
  final String id;
  final String name;
  final String? logo;

  Entreprise({
    required this.id,
    required this.name,
    this.logo,
  });

  factory Entreprise.fromJson(Map<String, dynamic> json) {
    return Entreprise(
      id: json['_id'],
      name: json['name'],
      logo: json['logo'],
    );
  }
}
