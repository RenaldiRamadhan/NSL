import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/database/db_constants.dart';

class _Acc {
  int played = 0, w = 0, d = 0, l = 0, gf = 0, ga = 0;
}

class StandingsComputer {
  final DatabaseHelper _dbHelper;

  StandingsComputer(this._dbHelper);

  Future<void> recomputeStandings(String tournamentId) async {
    final db = await _dbHelper.database;

    // 1. Fetch points config
    final cfgList = await db.query(
      DbConstants.tableTournaments,
      where: '${DbConstants.colId}=?',
      whereArgs: [tournamentId],
    );
    if (cfgList.isEmpty) return;
    final cfg = cfgList.first;
    
    final winPts = cfg[DbConstants.colWinPts] as int;
    final drawPts = cfg[DbConstants.colDrawPts] as int;
    final lossPts = cfg[DbConstants.colLossPts] as int;

    // 2. Fetch all played matches
    final matches = await db.query(
      DbConstants.tableMatches,
      where: '${DbConstants.colTournamentId}=? AND ${DbConstants.colStatus}=?',
      whereArgs: [tournamentId, 'played'],
    );

    // 3. Accumulate per-team stats
    final acc = <String, _Acc>{};
    for (final m in matches) {
      final h = m[DbConstants.colHomeTeamId] as String;
      final a = m[DbConstants.colAwayTeamId] as String;
      final hs = m[DbConstants.colHomeScore] as int;
      final as_ = m[DbConstants.colAwayScore] as int;

      acc.putIfAbsent(h, _Acc.new);
      acc.putIfAbsent(a, _Acc.new);
      
      acc[h]!.played++;
      acc[a]!.played++;
      
      acc[h]!.gf += hs;
      acc[h]!.ga += as_;
      
      acc[a]!.gf += as_;
      acc[a]!.ga += hs;
      
      if (hs > as_) {
        acc[h]!.w++;
        acc[a]!.l++;
      } else if (as_ > hs) {
        acc[h]!.l++;
        acc[a]!.w++;
      } else {
        acc[h]!.d++;
        acc[a]!.d++;
      }
    }

    // 4. Batch upsert
    final batch = db.batch();
    acc.forEach((teamId, s) {
      final pts = s.w * winPts + s.d * drawPts + s.l * lossPts;
      batch.insert(
        DbConstants.tableStandings,
        {
          DbConstants.colId: '\$tournamentId-\$teamId',
          DbConstants.colTournamentId: tournamentId,
          DbConstants.colTeamId: teamId,
          DbConstants.colPlayed: s.played,
          DbConstants.colWon: s.w,
          DbConstants.colDrawn: s.d,
          DbConstants.colLost: s.l,
          DbConstants.colGoalsFor: s.gf,
          DbConstants.colGoalsAgainst: s.ga,
          DbConstants.colGoalDiff: s.gf - s.ga,
          DbConstants.colPoints: pts,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
    await batch.commit(noResult: true);
  }
}
