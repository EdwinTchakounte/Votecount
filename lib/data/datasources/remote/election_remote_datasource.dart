import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:votecount/core/services/supabase/supabase_client_service.dart';

import '../../models/election_model.dart';

abstract class ElectionRemoteDatasource {
  Future<List<ElectionModel>> getEligibleElections({
    required String userId,
    required String etablissementId,
    String? filiereId,
    String? niveauId,
  });
}

class ElectionRemoteDatasourceImpl implements ElectionRemoteDatasource {
  final SupabaseClient _client = SupabaseClientService.client;

  @override
  Future<List<ElectionModel>> getEligibleElections({
    required String userId,
    required String etablissementId,
    String? filiereId,
    String? niveauId,
  }) async {
    // 1️⃣ récupérer les élections déjà participées
    final participated = await _client
        .from('election_participants')
        .select('election_id')
        .eq('user_id', userId);

    final participatedIds = (participated as List)
        .map((e) => e['election_id'] as String)
        .toList();

    // 2️⃣ construire la requête élections
    var query = _client
        .from('elections')
        .select('''
          *,
          filiere:filieres ( id, nom ),
          niveau:niveaux ( id, code )
        ''')
        .eq('etablissement_id', etablissementId)
        .inFilter('statut', ['EN_COURS', 'PREVUE']);

    // 3️⃣ filtre filière
    if (filiereId != null) {
      query = query.or(
        'filiere_id.eq.$filiereId,filiere_id.is.null',
      );
    }

    // 4️⃣ filtre niveau
    if (niveauId != null) {
      query = query.or(
        'niveau_id.eq.$niveauId,niveau_id.is.null',
      );
    }

    final res = await query.order('start_at', ascending: false);

    // 5️⃣ exclure côté Dart les élections déjà participées
    // final filtered = (res as List)
    //     .where(
    //       (e) => !participatedIds.contains(e['id']),
    //     )
    //     .toList();

    return res
        .map((e) => ElectionModel.fromMap(e))
        .toList();
  }
}
