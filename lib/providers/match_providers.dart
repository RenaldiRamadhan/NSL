import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/database/database_helper.dart';
import '../features/fixture/data/round_repository.dart';
import '../features/fixture/data/match_repository.dart';
import '../features/fixture/domain/round.dart';
import '../features/match/domain/match.dart';
import '../features/tournament/domain/tournament.dart';
import 'tournament_providers.dart';

part 'match_providers.g.dart';

@riverpod
RoundRepository roundRepository(RoundRepositoryRef ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return RoundRepository(dbHelper);
}

@riverpod
MatchRepository matchRepository(MatchRepositoryRef ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return MatchRepository(dbHelper);
}

@riverpod
class Rounds extends _$Rounds {
  @override
  Future<List<Round>> build(String tourId) async {
    final repo = ref.watch(roundRepositoryProvider);
    return repo.getByTournament(tourId);
  }
}

@riverpod
class Matches extends _$Matches {
  @override
  Future<List<Match>> build(String roundId) async {
    final repo = ref.watch(matchRepositoryProvider);
    return repo.getByRound(roundId);
  }

  Future<void> submitScore(String matchId, int home, int away) async {
    final repo = ref.watch(matchRepositoryProvider);
    await repo.updateScore(matchId, home, away);
    ref.invalidateSelf();
    // In a real app we would trigger standings update from here or a service layer.
  }
}
