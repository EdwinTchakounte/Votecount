import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/supabase/supabase_client_service.dart';
import '../providers/user_provider.dart';

final participationProvider =
    AsyncNotifierProvider<ParticipationNotifier, void>(
  ParticipationNotifier.new,
);

class ParticipationNotifier extends AsyncNotifier<void> {
  final SupabaseClient _client = SupabaseClientService.client;

  @override
  Future<void> build() async {
    // état initial (rien à charger)
  }

  /// participationType : ELECTEUR | CANDIDAT
  Future<void> participate({
    required String electionId,
    required String participationType,
  }) async {
    state = const AsyncLoading();

    try {
      final user = await ref.read(currentUserProfileProvider.future);
      if (user == null) {
        throw Exception('Utilisateur non authentifié');
      }

      // Vérifier participation existante
      final existing = await _client
          .from('election_participants')
          .select('id')
          .eq('election_id', electionId)
          .eq('user_id', user.id)
          .maybeSingle();

      if (existing != null) {
        throw Exception('Vous participez déjà à cette élection');
      }

      await _client.from('election_participants').insert({
        'election_id': electionId,
        'user_id': user.id,
        'participation_type': participationType,
        'is_eligible': true,
        'has_voted': false,
      });

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}
