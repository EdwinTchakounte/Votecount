import '../../domain/entities/etablissement.dart';

class EtablissementModel extends Etablissement {
  EtablissementModel({required super.id, required super.nom});

  factory EtablissementModel.fromMap(Map<String, dynamic> map) {
    return EtablissementModel(
      id: map['id'],
      nom: map['nom'],
    );
  }
}
