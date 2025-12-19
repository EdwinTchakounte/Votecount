import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/supabase/supabase_client_service.dart';
import '../providers/user_provider.dart';

/// 🔐 Provider de gestion du vote (anonyme)
final voteProvider =
    AsyncNotifierProvider<VoteController, void>(
  VoteController.new,
);


class VoteController extends AsyncNotifier<void> {
  final SupabaseClient client = SupabaseClientService.client;

  @override
  Future<void> build() async {
    // rien à initialiser
  }

  Future<void> vote({
    required String electionId,
    required String candidatParticipantId,
  }) async {
    state = const AsyncLoading();

    try {
      // 1️⃣ Utilisateur connecté
      final user =
          await ref.read(currentUserProfileProvider.future);

      if (user == null) {
        throw Exception('Utilisateur non authentifié');
      }

      // 2️⃣ Vérifier participation
      final participant = await client
          .from('election_participants')
          .select()
          .eq('election_id', electionId)
          .eq('user_id', user.id)
          .maybeSingle();

      if (participant == null) {
        throw Exception('Vous ne participez pas à ce scrutin');
      }

      if (participant['has_voted'] == true) {
        throw Exception('Vous avez déjà voté');
      }

      // 3️⃣ Générer token
      final token = await client
          .from('vote_tokens')
          .insert({
            'election_id': electionId,
            'expires_at':
                DateTime.now().add(const Duration(minutes: 10)),
          })
          .select()
          .single();

      // 4️⃣ Enregistrer vote anonyme
      await client.from('votes').insert({
        'election_id': electionId,
        'candidat_participant_id': candidatParticipantId,
        'token_id': token['id'],
      });

      // 5️⃣ Marquer participant
      await client.from('election_participants').update({
        'has_voted': true,
      }).eq('id', participant['id']);

      // 6️⃣ Marquer token utilisé
      await client.from('vote_tokens').update({
        'used': true,
      }).eq('id', token['id']);

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
