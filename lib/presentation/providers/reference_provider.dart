import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:votecount/data/datasources/remote/reference_remote.dart';
import '../../data/repositories/reference_repository_impl.dart';
import '../../domain/entities/etablissement.dart';
import '../../domain/entities/filiere.dart';
import '../../domain/entities/niveau.dart';

final referenceDatasourceProvider =
    Provider<ReferenceRemoteDatasource>((ref) {
  return ReferenceRemoteDatasourceImpl();
});

final referenceRepositoryProvider =
    Provider<ReferenceRepositoryImpl>((ref) {
  return ReferenceRepositoryImpl(ref.read(referenceDatasourceProvider));
});

final etablissementsProvider =
    FutureProvider<List<Etablissement>>((ref) {
  return ref.read(referenceRepositoryProvider).getEtablissements();
});

final filieresProvider =
    FutureProvider.family<List<Filiere>, String>((ref, etablissementId) {
  return ref
      .read(referenceRepositoryProvider)
      .getFilieresByEtablissement(etablissementId);
});

final niveauxProvider =
    FutureProvider.family<List<Niveau>, String>((ref, filiereId) {
  return ref
      .read(referenceRepositoryProvider)
      .getNiveauxByFiliere(filiereId);
});
