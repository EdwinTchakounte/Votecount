import '../../domain/entities/election.dart';
import '../../domain/repositories/election_repository.dart';
import '../datasources/remote/election_remote_datasource.dart';

class ElectionRepositoryImpl implements ElectionRepository {
  final ElectionRemoteDatasource remote;

  ElectionRepositoryImpl(this.remote);

  @override
  Future<List<Election>> getEligibleElections({
    required String userId,
    required String etablissementId,
    String? filiereId,
    String? niveauId,
  }) {
    return remote.getEligibleElections(
      userId: userId,
      etablissementId: etablissementId,
      filiereId: filiereId,
      niveauId: niveauId,
    );
  }
}
