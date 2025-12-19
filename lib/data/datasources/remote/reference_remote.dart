import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:votecount/core/services/supabase/supabase_client_service.dart';
import '../../models/etablissement_model.dart';
import '../../models/filiere_model.dart';
import '../../models/niveau_model.dart';

abstract class ReferenceRemoteDatasource {
  Future<List<EtablissementModel>> getEtablissements();
  Future<List<FiliereModel>> getFilieresByEtablissement(String etablissementId);
  Future<List<NiveauModel>> getNiveauxByFiliere(String filiereId);
}

class ReferenceRemoteDatasourceImpl implements ReferenceRemoteDatasource {
  final SupabaseClient _client = SupabaseClientService.client;

  @override
  Future<List<EtablissementModel>> getEtablissements() async {
    final res = await _client.from('etablissements').select();
    return (res as List)
        .map((e) => EtablissementModel.fromMap(e))
        .toList();
  }

  @override
  Future<List<FiliereModel>> getFilieresByEtablissement(
      String etablissementId) async {
    final res = await _client
        .from('filieres')
        .select()
        .eq('etablissement_id', etablissementId);

    return (res as List)
        .map((e) => FiliereModel.fromMap(e))
        .toList();
  }

  @override
  Future<List<NiveauModel>> getNiveauxByFiliere(String filiereId) async {
    final res = await _client
        .from('niveaux')
        .select()
        .eq('filiere_id', filiereId);

    return (res as List)
        .map((e) => NiveauModel.fromMap(e))
        .toList();
  }
}
