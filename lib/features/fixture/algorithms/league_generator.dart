import 'dart:math';

/// homeAway=false: N-1 rounds total
/// homeAway=true : 2*(N-1) rounds total (second leg swaps home/away)
/// Odd team count: pad with 'BYE' sentinel — BYE pairs NOT inserted into DB
List<List<(String, String)>> generateLeagueFixtures({
  required List<String> teamIds,
  required bool homeAway,
}) {
  final teams = List<String>.from(teamIds)..shuffle(Random.secure());
  if (teams.length % 2 != 0) teams.add('BYE');
  final n = teams.length;
  final rounds = <List<(String, String)>>[];

  for (int r = 0; r < n - 1; r++) {
    final round = <(String, String)>[];
    for (int i = 0; i < n ~/ 2; i++) {
      final home = teams[i];
      final away = teams[n - 1 - i];
      if (home != 'BYE' && away != 'BYE') round.add((home, away));
    }
    rounds.add(round);
    // Rotate: fix teams[0], rotate teams[1..]
    teams.insert(1, teams.removeLast());
  }

  if (homeAway) {
    final leg2 = rounds.map((r) => r.map((m) => (m.$2, m.$1)).toList()).toList();
    return [...rounds, ...leg2];
  }
  return rounds;
}
