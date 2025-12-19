class UserEntity {
  final String id;
  final String nom;
  final String prenom;
  final String userType;
  final String? etablissementId;
  final String? filiereId;
  final String? niveauId;

  const UserEntity({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.userType,
    this.etablissementId,
    this.filiereId,
    this.niveauId,
  });
}
