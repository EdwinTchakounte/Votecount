import 'package:votecount/data/datasources/remote/reference_remote.dart';

import '../../domain/entities/etablissement.dart';
import '../../domain/entities/filiere.dart';
import '../../domain/entities/niveau.dart';
import '../../domain/repositories/reference_repository.dart';


class ReferenceRepositoryImpl implements ReferenceRepository {
  final ReferenceRemoteDatasource remote;

  ReferenceRepositoryImpl(this.remote);

  @override
  Future<List<Etablissement>> getEtablissements() =>
      remote.getEtablissements();

  @override
  Future<List<Filiere>> getFilieresByEtablissement(String id) =>
      remote.getFilieresByEtablissement(id);

  @override
  Future<List<Niveau>> getNiveauxByFiliere(String id) =>
      remote.getNiveauxByFiliere(id);
}
