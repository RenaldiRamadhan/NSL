import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/database/db_constants.dart';
import '../domain/team.dart';
import 'team_photo_service.dart';

abstract class ITeamRepository {
  Future<List<Team>> getByTournament(String tourId);
  Future<void> upsertTeam(Team t, {String? newPhotoPath, bool removePhoto = false});
  Future<void> delete(String teamId);
  Future<void> reorderSeeds(String tourId, List<String> orderedIds);
}

class TeamRepository implements ITeamRepository {
  final DatabaseHelper _dbHelper;
  final TeamPhotoService _photoService;

  TeamRepository(this._dbHelper, this._photoService);

  @override
  Future<List<Team>> getByTournament(String tourId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DbConstants.tableTeams,
      where: '${DbConstants.colTournamentId} = ?',
      whereArgs: [tourId],
      orderBy: '${DbConstants.colSeed} ASC, ${DbConstants.colName} ASC',
    );
    return maps.map((e) => Team.fromDbMap(e)).toList();
  }

  @override
  Future<void> upsertTeam(Team team, {String? newPhotoPath, bool removePhoto = false}) async {
    final db = await _dbHelper.database;
    String? finalPhotoPath = team.photoPath;

    if (removePhoto) {
      await _photoService.deleteIfExists(team.photoPath);
      finalPhotoPath = null;
    } else if (newPhotoPath != null && newPhotoPath != team.photoPath) {
      await _photoService.deleteIfExists(team.photoPath);
      finalPhotoPath = newPhotoPath;
    }

    await db.insert(
      DbConstants.tableTeams,
      {
        DbConstants.colId: team.id,
        DbConstants.colTournamentId: team.tournamentId,
        DbConstants.colName: team.name,
        DbConstants.colPhotoPath: finalPhotoPath,
        DbConstants.colSeed: team.seed,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> delete(String teamId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DbConstants.tableTeams,
      where: '${DbConstants.colId} = ?',
      whereArgs: [teamId],
    );
    if (maps.isNotEmpty) {
      final team = Team.fromDbMap(maps.first);
      await _photoService.deleteIfExists(team.photoPath);
    }

    await db.delete(
      DbConstants.tableTeams,
      where: '${DbConstants.colId} = ?',
      whereArgs: [teamId],
    );
  }

  @override
  Future<void> reorderSeeds(String tourId, List<String> orderedIds) async {
    final db = await _dbHelper.database;
    final batch = db.batch();
    for (int i = 0; i < orderedIds.length; i++) {
      batch.update(
        DbConstants.tableTeams,
        {DbConstants.colSeed: i + 1},
        where: '${DbConstants.colId} = ?',
        whereArgs: [orderedIds[i]],
      );
    }
    await batch.commit(noResult: true);
  }
}
