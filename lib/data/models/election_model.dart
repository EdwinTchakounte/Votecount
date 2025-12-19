import '../../domain/entities/election.dart';

class ElectionModel extends Election {
  ElectionModel({
    required super.id,
    required super.titre,
    required super.startAt,
    required super.endAt,
    required super.statut,
  });

  factory ElectionModel.fromMap(Map<String, dynamic> map) {
    return ElectionModel(
      id: map['id'],
      titre: map['titre'],
      startAt: DateTime.parse(map['start_at']),
      endAt: DateTime.parse(map['end_at']),
      statut: map['statut'],
    );
  }
}
