class Stagiaire {
  final String id;
  final String firstName;
  final String lastName;
  final String email;

  Stagiaire({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  // Factory pour créer une instance de stagiaire à partir d'un Map (JSON)
  factory Stagiaire.fromJson(Map<String, dynamic> json) {
    return Stagiaire(
      id: json['_id'] ?? '', // MongoDB utilise _id
      firstName: json['firstName'] ?? 'Prénom non trouvé',
      lastName: json['lastName'] ?? 'Nom non trouvé',
      email: json['email'] ?? 'Email non trouvé',
    );
  }



  /// Retourne le nom complet de l'utilisateur (ex: "John Doe").
  String get fullName => '$firstName $lastName';

  /// Calcule et retourne les initiales de l'utilisateur (ex: "JD").
  String get initials {
    String firstInitial = firstName.isNotEmpty ? firstName[0] : '';
    String lastInitial = lastName.isNotEmpty ? lastName[0] : '';
    return (firstInitial + lastInitial).toUpperCase();
  }

// ================================
}
