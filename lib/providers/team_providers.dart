import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'tournament_providers.dart';
import '../features/team/data/team_repository.dart';
import '../features/team/domain/team.dart';

part 'team_providers.g.dart';

@riverpod
TeamRepository teamRepository(TeamRepositoryRef ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  final photoService = ref.watch(teamPhotoServiceProvider);
  return TeamRepository(dbHelper, photoService);
}

@riverpod
class Teams extends _$Teams {
  @override
  Future<List<Team>> build(String tourId) async {
    final repo = ref.watch(teamRepositoryProvider);
    return repo.getByTournament(tourId);
  }

  Future<void> addOrUpdate(Team team, {String? newPhotoPath, bool removePhoto = false}) async {
    final repo = ref.watch(teamRepositoryProvider);
    await repo.upsertTeam(team, newPhotoPath: newPhotoPath, removePhoto: removePhoto);
    ref.invalidateSelf();
  }

  Future<void> delete(String teamId) async {
    final repo = ref.watch(teamRepositoryProvider);
    await repo.delete(teamId);
    ref.invalidateSelf();
  }

  Future<void> reorderSeeds(List<String> orderedIds) async {
    final repo = ref.watch(teamRepositoryProvider);
    await repo.reorderSeeds(tourId, orderedIds);
    ref.invalidateSelf();
  }
}
