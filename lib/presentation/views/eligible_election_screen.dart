import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/color.dart';
import '../providers/election_provider.dart';
import '../providers/participation_provider.dart';

class EligibleElectionsScreen extends ConsumerWidget {
  const EligibleElectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final electionsAsync = ref.watch(eligibleElectionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Scrutins disponibles'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(36),
          child: Padding(
            padding: EdgeInsets.only(left: 16, bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Élections correspondant à votre profil académique',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ),
      ),
      body: electionsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (_, __) => const _ErrorState(),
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
              );
            },
          );
        },
      ),
    );
  }
}

// ===================================================================
// CARD ÉLECTION
// ===================================================================

class _ElectionCard extends ConsumerWidget {
  final dynamic election;

  const _ElectionCard({required this.election});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusColor = _statusColor(election.statut);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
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
          // 🔹 HEADER
          Row(
            children: [
              const Icon(Icons.how_to_vote_outlined,
                  color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  election.titre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _StatusBadge(
                label: election.statut,
                color: statusColor,
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 📅 DATES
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

          const SizedBox(height: 18),

          // ▶ ACTION
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: election.statut == 'EN_COURS'
                  ? () async {
                      final role =
                          await showModalBottomSheet<String>(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        builder: (_) =>
                            const _ParticipationBottomSheet(),
                      );

                      if (role == null) return;

                      // 🔹 Enregistrement participation
                      await ref
                          .read(participationProvider.notifier)
                          .participate(
                            electionId: election.id,
                            participationType: role,
                          );

                      if (!context.mounted) return;

                      // 🔹 Redirection vers STATISTIQUES
                      Navigator.pushNamed(
                        context,
                        '/election-stats',
                        arguments: {
                          'electionId': election.id,
                          'participationType': role,
                        },
                      );
                    }
                  : null,
              child: const Text(
                'Participer',
                style: TextStyle(fontSize: 16),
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

  String _formatDateRange(DateTime start, DateTime end) {
    return '${_formatDate(start)} - ${_formatDate(end)}';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

// ===================================================================
// BOTTOM SHEET – CHOIX DU RÔLE
// ===================================================================

class _ParticipationBottomSheet extends StatelessWidget {
  const _ParticipationBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Choisir votre rôle',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Comment souhaitez-vous participer à ce scrutin ?',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),

          _RoleOption(
            icon: Icons.how_to_vote,
            title: 'Électeur',
            subtitle: 'Voter pour un candidat',
            onTap: () => Navigator.pop(context, 'ELECTEUR'),
          ),
          const SizedBox(height: 12),
          _RoleOption(
            icon: Icons.person,
            title: 'Candidat',
            subtitle: 'Se présenter à l’élection',
            onTap: () => Navigator.pop(context, 'CANDIDAT'),
          ),
        ],
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, size: 36, color: AppColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

// ===================================================================
// UI STATES
// ===================================================================

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.how_to_vote_outlined,
              size: 72, color: AppColors.textSecondary),
          SizedBox(height: 16),
          Text(
            'Aucune élection disponible',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Aucun scrutin ne correspond à votre profil académique.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline,
              size: 72, color: AppColors.error),
          SizedBox(height: 16),
          Text(
            'Erreur de chargement',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Impossible de charger les élections.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ===================================================================
// STATUS BADGE
// ===================================================================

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
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _formatLabel(label),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  String _formatLabel(String statut) {
    switch (statut) {
      case 'EN_COURS':
        return 'En cours';
      case 'PREVUE':
        return 'À venir';
      case 'CLOTUREE':
        return 'Clôturée';
      default:
        return statut;
    }
  }
}
