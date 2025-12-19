import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.nom,
    required super.prenom,
    required super.userType,
    super.etablissementId,
    super.filiereId,
    super.niveauId,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      nom: map['nom'] as String,
      prenom: map['prenom'] as String,
      userType: map['user_type'] as String,
      etablissementId: map['etablissement_id'] as String?,
      filiereId: map['filiere_id'] as String?,
      niveauId: map['niveau_id'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'user_type': userType,
      'etablissement_id': etablissementId,
      'filiere_id': filiereId,
      'niveau_id': niveauId,
    };
  }
}
