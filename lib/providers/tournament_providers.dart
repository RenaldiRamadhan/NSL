import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/database/database_helper.dart';
import '../features/tournament/data/tournament_repository.dart';
import '../features/tournament/domain/tournament.dart';
import '../features/team/data/team_photo_service.dart';

part 'tournament_providers.g.dart';

@riverpod
DatabaseHelper databaseHelper(DatabaseHelperRef ref) {
  return DatabaseHelper();
}

@riverpod
TeamPhotoService teamPhotoService(TeamPhotoServiceRef ref) {
  return TeamPhotoService();
}

@riverpod
TournamentRepository tournamentRepository(TournamentRepositoryRef ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  final photoService = ref.watch(teamPhotoServiceProvider);
  return TournamentRepository(dbHelper, photoService);
}

@riverpod
class TournamentList extends _$TournamentList {
  @override
  Future<List<Tournament>> build() async {
    final repo = ref.watch(tournamentRepositoryProvider);
    return repo.getAll();
  }

  Future<void> create(Tournament tournament) async {
    final repo = ref.watch(tournamentRepositoryProvider);
    await repo.create(tournament);
    ref.invalidateSelf();
  }

  Future<void> updateTournament(Tournament tournament) async {
    final repo = ref.watch(tournamentRepositoryProvider);
    await repo.update(tournament);
    ref.invalidateSelf();
  }

  Future<void> delete(String id) async {
    final repo = ref.watch(tournamentRepositoryProvider);
    await repo.delete(id);
    ref.invalidateSelf();
  }
}

@riverpod
class ActiveTournament extends _$ActiveTournament {
  @override
  String? build() => null;

  void setActive(String? id) {
    state = id;
  }
}
