import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/database/db_constants.dart';
import '../../match/domain/match.dart' as dom;

abstract class IMatchRepository {
  Future<List<dom.Match>> getByRound(String roundId);
  Future<dom.Match?> getById(String id);
  Future<void> upsertMatch(dom.Match m);
  Future<void> updateScore(String matchId, int home, int away);
}

class MatchRepository implements IMatchRepository {
  final DatabaseHelper _dbHelper;

  MatchRepository(this._dbHelper);

  @override
  Future<List<dom.Match>> getByRound(String roundId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DbConstants.tableMatches,
      where: '${DbConstants.colRoundId} = ?',
      whereArgs: [roundId],
    );
    return maps.map((e) => dom.MatchMapper.fromDbMap(e)).toList();
  }

  @override
  Future<dom.Match?> getById(String id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DbConstants.tableMatches,
      where: '${DbConstants.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return dom.MatchMapper.fromDbMap(maps.first);
    }
    return null;
  }

  @override
  Future<void> upsertMatch(dom.Match m) async {
    final db = await _dbHelper.database;
    await db.insert(
      DbConstants.tableMatches,
      m.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateScore(String matchId, int home, int away) async {
    final db = await _dbHelper.database;
    await db.update(
      DbConstants.tableMatches,
      {
        DbConstants.colHomeScore: home,
        DbConstants.colAwayScore: away,
        DbConstants.colStatus: 'played',
        DbConstants.colPlayedAt: DateTime.now().toIso8601String(),
      },
      where: '${DbConstants.colId} = ?',
      whereArgs: [matchId],
    );
  }
}
