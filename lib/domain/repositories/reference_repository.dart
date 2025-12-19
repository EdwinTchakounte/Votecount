import '../entities/etablissement.dart';
import '../entities/filiere.dart';
import '../entities/niveau.dart';

abstract class ReferenceRepository {
  Future<List<Etablissement>> getEtablissements();
  Future<List<Filiere>> getFilieresByEtablissement(String etablissementId);
  Future<List<Niveau>> getNiveauxByFiliere(String filiereId);
}
