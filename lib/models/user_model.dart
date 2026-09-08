// lib/models/user_model.dart

class UserModel {
  final int id;
  final String nom;
  final String? prenom;
  final String? email;
  final String? role;
  final bool? actif;
  final String? dateCreation;

  UserModel({
    required this.id,
    required this.nom,
    this.prenom,
    this.email,
    this.role,
    this.actif,
    this.dateCreation,
  });

  // ✅ Convertir JSON vers UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      actif: json['actif'] ?? true,
      dateCreation: json['date_creation'] ?? '',
    );
  }

  // ✅ Convertir UserModel vers JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'role': role,
      'actif': actif,
      'date_creation': dateCreation,
    };
  }

  // ✅ GETTERS pour l'affichage
  String get fullName {
    if (prenom != null && prenom!.isNotEmpty && nom.isNotEmpty) {
      return '$prenom $nom';
    }
    return nom;
  }

  String get displayName {
    if (prenom != null && prenom!.isNotEmpty) {
      return prenom!;
    }
    return nom;
  }

  String get statutLabel {
    return actif == true ? 'actif' : 'inactif';
  }

  bool get isActive => actif == true;
  bool get isAdmin => role == 'admin';
}