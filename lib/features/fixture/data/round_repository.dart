import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/database/db_constants.dart';
import '../domain/round.dart';

abstract class IRoundRepository {
  Future<List<Round>> getByTournament(String tourId);
}

class RoundRepository implements IRoundRepository {
  final DatabaseHelper _dbHelper;

  RoundRepository(this._dbHelper);

  @override
  Future<List<Round>> getByTournament(String tourId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      DbConstants.tableRounds,
      where: '${DbConstants.colTournamentId} = ?',
      whereArgs: [tourId],
      orderBy: '${DbConstants.colRoundNumber} ASC',
    );
    return maps.map((e) => RoundMapper.fromDbMap(e)).toList();
  }
}
