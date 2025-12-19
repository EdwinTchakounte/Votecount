import '../../domain/entities/filiere.dart';

class FiliereModel extends Filiere {
  FiliereModel({
    required super.id,
    required super.nom,
    required super.etablissementId,
  });

  factory FiliereModel.fromMap(Map<String, dynamic> map) {
    return FiliereModel(
      id: map['id'],
      nom: map['nom'],
      etablissementId: map['etablissement_id'],
    );
  }
}
