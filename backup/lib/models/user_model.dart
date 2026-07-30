// lib/models/user_model.dart
class UserModel {
  final int id;
  final String username;
  final String? nom;
  final String? prenom;
  final String role;
  final String? email;

  UserModel({
    required this.id,
    required this.username,
    this.nom,
    this.prenom,
    required this.role,
    this.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      role: json['role'] ?? 'Utilisateur',
      email: json['email'] ?? '',
    );
  }

  // ✅ GETTER fullName pour afficher le nom complet
  String get fullName {
    if (nom != null && prenom != null && nom!.isNotEmpty && prenom!.isNotEmpty) {
      return '$prenom $nom';
    }
    return username;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nom': nom,
      'prenom': prenom,
      'role': role,
      'email': email,
    };
  }
}