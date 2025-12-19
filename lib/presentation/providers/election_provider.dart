import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/remote/election_remote_datasource.dart';
import '../../data/repositories/election_repository_impl.dart';
import '../../domain/entities/election.dart';
import '../providers/user_provider.dart';

final electionDatasourceProvider =
    Provider<ElectionRemoteDatasource>((ref) {
  return ElectionRemoteDatasourceImpl();
});

final electionRepositoryProvider =
    Provider<ElectionRepositoryImpl>((ref) {
  return ElectionRepositoryImpl(
    ref.read(electionDatasourceProvider),
  );
});

final eligibleElectionsProvider =
    FutureProvider<List<Election>>((ref) async {
  final user = ref.read(currentUserProfileProvider).value!;

  final repo = ref.read(electionRepositoryProvider);
  return repo.getEligibleElections(
    userId: user.id,
    etablissementId: user.etablissementId!,
    filiereId: user.filiereId,
    niveauId: user.niveauId,
  );
});

