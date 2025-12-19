import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/color.dart';
import '../providers/election_provider.dart';
import '../providers/participation_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final electionsAsync = ref.watch(eligibleElectionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Élections'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(36),
          child: Padding(
            padding: EdgeInsets.only(left: 16, bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Scrutins disponibles dans votre établissement',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ),
      ),
      body: electionsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (_, __) => _ErrorState(),
        data: (elections) {
          if (elections.isEmpty) {
            return const _EmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: elections.length,
            itemBuilder: (context, index) {
              return _ElectionCard(
                election: elections[index],
                ref: ref,
              );
            },
          );
        },
      ),
    );
  }
}

// ====================== CARD ======================

class _ElectionCard extends StatelessWidget {
  final dynamic election;
  final WidgetRef ref;

  const _ElectionCard({
    required this.election,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(election.statut);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Header
          Row(
            children: [
              const Icon(Icons.how_to_vote_outlined,
                  color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  election.titre,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _StatusBadge(
                label: election.statut.toUpperCase(),
                color: statusColor,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 📅 Dates
          Row(
            children: [
              const Icon(Icons.schedule, size: 18),
              const SizedBox(width: 6),
              Text(
                _formatDateRange(
                  election.startAt,
                  election.endAt,
                ),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ▶ ACTION
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Participer'),
              onPressed: election.statut == 'active'
                  ? () async {
                      final role = await showDialog<String>(
                        context: context,
                        builder: (_) => const _ParticipationDialog(),
                      );

                      if (role == null) return;

                      await ref
                          .read(participationProvider.notifier)
                          .participate(
                            electionId: election.id,
                            participationType:
                                role == 'candidat' ? 'CANDIDAT' : 'ELECTEUR',
                          );


                      if (context.mounted) {
                        Navigator.pushNamed(
                          context,
                          role == 'candidat'
                              ? '/waiting'
                              : '/vote',
                          arguments: election.id,
                        );
                      }
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String statut) {
    switch (statut) {
      case 'active':
        return Colors.green;
      case 'closed':
        return Colors.red;
      case 'scheduled':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _formatDateRange(DateTime start, DateTime end) {
    return '${_formatDate(start)} - ${_formatDate(end)}';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

// ====================== DIALOG ======================

class _ParticipationDialog extends StatelessWidget {
  const _ParticipationDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Participer à l’élection'),
      content: const Text(
        'Souhaitez-vous participer en tant que :',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, 'electeur'),
          child: const Text('Électeur'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, 'candidat'),
          child: const Text('Candidat'),
        ),
      ],
    );
  }
}

// ====================== STATUS BADGE ======================

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ====================== STATES ======================

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.how_to_vote_outlined,
              size: 72, color: AppColors.textSecondary),
          SizedBox(height: 16),
          Text(
            'Aucune élection disponible',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Erreur lors du chargement des élections',
        style: TextStyle(color: AppColors.error),
      ),
    );
  }
}
