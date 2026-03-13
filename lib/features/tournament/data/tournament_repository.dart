import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/database/db_constants.dart';
import '../domain/tournament.dart';
import '../../team/data/team_photo_service.dart';
import '../../team/domain/team.dart';

abstract class ITournamentRepository {
  Future<List<Tournament>> getAll();
  Future<Tournament?> getById(String id);
  Future<void> create(Tournament t);
  Future<void> update(Tournament t);
  Future<void> delete(String id);
}

class TournamentRepository implements ITournamentRepository {
  final DatabaseHelper _dbHelper;
  final TeamPhotoService _photoService;

  TournamentRepository(this._dbHelper, this._photoService);

  @override
  Future<List<Tournament>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DbConstants.tableTournaments,
      orderBy: '${DbConstants.colUpdatedAt} DESC',
    );
    return maps.map((e) => TournamentMapper.fromDbMap(e)).toList();
  }

  @override
  Future<Tournament?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DbConstants.tableTournaments,
      where: '${DbConstants.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return TournamentMapper.fromDbMap(maps.first);
    }
    return null;
  }

  @override
  Future<void> create(Tournament t) async {
    final db = await _dbHelper.database;
    await db.insert(
      DbConstants.tableTournaments,
      t.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> update(Tournament t) async {
    final db = await _dbHelper.database;
    await db.update(
      DbConstants.tableTournaments,
      t.toDbMap(),
      where: '${DbConstants.colId} = ?',
      whereArgs: [t.id],
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    
    // First, fetch all teams to delete their photos
    final teamMaps = await db.query(
      DbConstants.tableTeams,
      where: '${DbConstants.colTournamentId} = ?',
      whereArgs: [id],
    );
    
    final teams = teamMaps.map((e) => Team.fromJson(e)).toList();
    await _photoService.deleteAllForTournament(teams);

    // Cascades removes rounds, matches, standings, teams
    await db.delete(
      DbConstants.tableTournaments,
      where: '${DbConstants.colId} = ?',
      whereArgs: [id],
    );
  }
}
