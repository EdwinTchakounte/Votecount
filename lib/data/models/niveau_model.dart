import '../../domain/entities/niveau.dart';

class NiveauModel extends Niveau {
  NiveauModel({
    required super.id,
    required super.code,
    required super.filiereId,
  });

  factory NiveauModel.fromMap(Map<String, dynamic> map) {
    return NiveauModel(
      id: map['id'],
      code: map['code'],
      filiereId: map['filiere_id'],
    );
  }
}
