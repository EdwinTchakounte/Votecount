import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:votecount/core/services/supabase/supabase_client_service.dart';
import 'package:votecount/data/models/election_model.dart';
import 'package:votecount/data/models/election_stats_model.dart';
import '../providers/user_provider.dart';

final electionStatsProvider =
    FutureProvider.family<ElectionStats, String>(
  (ref, electionId) async {
    final client = SupabaseClientService.client;

    final user = await ref.read(currentUserProfileProvider.future);
    if (user == null) {
      throw Exception('Utilisateur non authentifié');
    }

    // 1️⃣ Élection
    final electionRes = await client
        .from('elections')
        .select()
        .eq('id', electionId)
        .single();

    final election = ElectionModel.fromMap(electionRes);

    // 2️⃣ Participants candidats
    final candidatsRes = await client
        .from('election_participants')
        .select('''
          id,
          users ( nom, prenom )
        ''')
        .eq('election_id', electionId)
        .eq('participation_type', 'CANDIDAT');

    // 3️⃣ Votes
    final votesRes = await client
        .from('votes')
        .select('candidat_participant_id');

    final voteCounts = <String, int>{};
    for (final v in votesRes as List) {
      final id = v['candidat_participant_id'];
      voteCounts[id] = (voteCounts[id] ?? 0) + 1;
    }

    final candidats = (candidatsRes as List).map((c) {
      final userMap = c['users'];
      final fullName =
          '${userMap['nom']} ${userMap['prenom']}';

      return CandidateStats(
        participantId: c['id'],
        nomComplet: fullName,
        voteCount: voteCounts[c['id']] ?? 0,
      );
    }).toList();

    final totalVotes =
        voteCounts.values.fold(0, (a, b) => a + b);

    // 4️⃣ A-t-il déjà voté ?
    final hasVotedRes = await client
        .from('election_participants')
        .select('has_voted')
        .eq('election_id', electionId)
        .eq('user_id', user.id)
        .maybeSingle();

    final hasVoted =
        hasVotedRes != null && hasVotedRes['has_voted'] == true;

    return ElectionStats(
      election: election,
      candidats: candidats,
      totalVotes: totalVotes,
      hasVoted: hasVoted,
    );
  },
);
