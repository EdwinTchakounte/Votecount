import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:votecount/presentation/controllers/vote_controller.dart';
import 'package:votecount/presentation/providers/election_stats_provider.dart';

import '../../core/theme/color.dart';

class ElectionStatsScreen extends ConsumerWidget {
  const ElectionStatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final electionId = args['electionId'] as String;

    final statsAsync =
        ref.watch(electionStatsProvider(electionId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Statistiques du scrutin'),
      ),
      body: statsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (_, __) => const _ErrorState(),
        data: (data) {
          final election = data.election;
          final candidats = data.candidats;
          final totalVotes = data.totalVotes;
          final hasVoted = data.hasVoted;
          final isClosed = election.statut == 'CLOTUREE';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ElectionHeader(
                title: election.titre,
                statut: election.statut,
              ),
              const SizedBox(height: 24),

              const Text(
                'Candidats',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              ...candidats.map(
                (c) => _CandidateCard(
                  candidat: c,
                  totalVotes: totalVotes,
                  canVote: !hasVoted && !isClosed,
                  onVote: () async {
                    await ref
                        .read(voteProvider.notifier)
                        .vote(
                          electionId: electionId,
                          candidatParticipantId:
                              c.participantId,
                        );

                    ref.invalidate(
                        electionStatsProvider(electionId));
                  },
                ),
              ),

              const SizedBox(height: 24),

              if (hasVoted)
                _InfoBanner(
                  icon: Icons.check_circle,
                  color: Colors.green,
                  message:
                      'Vous avez déjà voté pour cette élection.',
                ),

              if (isClosed)
                _InfoBanner(
                  icon: Icons.lock,
                  color: Colors.red,
                  message:
                      'Cette élection est clôturée.',
                ),
            ],
          );
        },
      ),
      
    );
  }
}


class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String message;

  const _InfoBanner({
    required this.icon,
    required this.color,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Erreur lors du chargement des statistiques',
        style: TextStyle(color: AppColors.error),
      ),
    );
  }
}


class _ElectionHeader extends StatelessWidget {
  final String title;
  final String statut;

  const _ElectionHeader({
    required this.title,
    required this.statut,
  });

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(statut);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🗳️ Titre
          Row(
            children: [
              const Icon(
                Icons.how_to_vote,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 🏷️ Statut
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _formatStatut(statut),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String statut) {
    switch (statut) {
      case 'EN_COURS':
        return Colors.green;
      case 'PREVUE':
        return Colors.orange;
      case 'CLOTUREE':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatStatut(String statut) {
    switch (statut) {
      case 'EN_COURS':
        return 'Élection en cours';
      case 'PREVUE':
        return 'Élection à venir';
      case 'CLOTUREE':
        return 'Élection clôturée';
      default:
        return statut;
    }
  }
}


class _CandidateCard extends StatelessWidget {
  final dynamic candidat;
  final int totalVotes;
  final bool canVote;
  final VoidCallback onVote;

  const _CandidateCard({
    required this.candidat,
    required this.totalVotes,
    required this.canVote,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    final votes = candidat.voteCount;
    final percentage =
        totalVotes == 0 ? 0.0 : votes / totalVotes;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 👤 Nom candidat
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  candidat.nomComplet,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                '$votes voix',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 📊 Progression
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 8),

          // 📈 Pourcentage
          Text(
            '${(percentage * 100).toStringAsFixed(1)} %',
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),

          if (canVote) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onVote,
                child: const Text('Voter'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
