import 'package:votecount/domain/entities/election.dart';

class ElectionStats {
  final Election election;
  final List<CandidateStats> candidats;
  final int totalVotes;
  final bool hasVoted;

  ElectionStats({
    required this.election,
    required this.candidats,
    required this.totalVotes,
    required this.hasVoted,
  });
}

class CandidateStats {
  final String participantId;
  final String nomComplet;
  final int voteCount;

  CandidateStats({
    required this.participantId,
    required this.nomComplet,
    required this.voteCount,
  });
}
