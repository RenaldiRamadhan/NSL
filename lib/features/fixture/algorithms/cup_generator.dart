import 'dart:math';
import '../../match/domain/match.dart'; // We'll create this later

/// Seeds: 1 vs N, 2 vs N-1, ...
/// Pad to next power of 2 with BYE. BYE opponents auto-advance
List<(String, String)> generateCupRound1({
  required List<String> seededTeams, 
}) {
  final n = _nextPow2(seededTeams.length);
  final padded = [...seededTeams, ...List.filled(n - seededTeams.length, 'BYE')];
  return [
    for (int i = 0; i < n ~/ 2; i++) (padded[i], padded[n - 1 - i])
  ];
}

/// Called after all matches in a round are PLAYED to generate next round.
List<(String, String)> advanceCupRound(List<Match> completedRound) {
  final winners = completedRound.map(_pickWinner).toList();
  return [for (int i = 0; i < winners.length; i += 2) (winners[i], winners[i+1])];
}

String _pickWinner(Match m) =>
    m.homeScore! > m.awayScore! ? m.homeTeamId : m.awayTeamId;

String cupRoundLabel(int totalTeams, int roundIndex) {
  final remaining = totalTeams ~/ pow(2, roundIndex);
  return switch (remaining) {
    2  => 'Final',
    4  => 'Semi Final',
    8  => 'Quarter Final',
    16 => 'Round of 16',
    32 => 'Round of 32',
    _  => 'Round \${roundIndex + 1}',
  };
}

int _nextPow2(int n) { 
  int p = 1; 
  while (p < n) {
     p <<= 1; 
  }
  return p; 
}
