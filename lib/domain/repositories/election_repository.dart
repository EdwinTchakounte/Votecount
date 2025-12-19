import '../entities/election.dart';

abstract class ElectionRepository {
  Future<List<Election>> getEligibleElections({
    required String userId,
    required String etablissementId,
    String? filiereId,
    String? niveauId,
  });
}
