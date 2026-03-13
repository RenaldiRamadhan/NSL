import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/database/database_helper.dart';
import '../../core/database/db_constants.dart';
import 'tournament_providers.dart';

part 'standings_providers.freezed.dart';
part 'standings_providers.g.dart';

@freezed
class Standing with _$Standing {
  const factory Standing({
    required String id,
    required String tournamentId,
    required String teamId,
    required String teamName,
    String? teamPhotoPath,
    required int played,
    required int won,
    required int drawn,
    required int lost,
    required int goalsFor,
    required int goalsAgainst,
    required int goalDiff,
    required int points,
  }) = _Standing;
}

@riverpod
class Standings extends _$Standings {
  @override
  Future<List<Standing>> build(String tourId) async {
    final dbHelper = ref.watch(databaseHelperProvider);
    final db = await dbHelper.database;
    
    // Standings read query:
    const query = '''
      SELECT
        s.${DbConstants.colId}, s.${DbConstants.colTournamentId}, s.${DbConstants.colTeamId},
        t.${DbConstants.colName} AS team_name,
        t.${DbConstants.colPhotoPath},
        s.${DbConstants.colPlayed}, s.${DbConstants.colWon}, s.${DbConstants.colDrawn}, s.${DbConstants.colLost},
        s.${DbConstants.colGoalsFor}, s.${DbConstants.colGoalsAgainst}, s.${DbConstants.colGoalDiff}, s.${DbConstants.colPoints}
      FROM ${DbConstants.tableStandings} s
      JOIN ${DbConstants.tableTeams} t ON t.${DbConstants.colId} = s.${DbConstants.colTeamId}
      WHERE s.${DbConstants.colTournamentId} = ?
      ORDER BY s.${DbConstants.colPoints} DESC, s.${DbConstants.colGoalDiff} DESC, s.${DbConstants.colGoalsFor} DESC, t.${DbConstants.colName} ASC
    ''';

    final maps = await db.rawQuery(query, [tourId]);
    return maps.map((s) => Standing(
      id: s[DbConstants.colId] as String,
      tournamentId: s[DbConstants.colTournamentId] as String,
      teamId: s[DbConstants.colTeamId] as String,
      teamName: s['team_name'] as String,
      teamPhotoPath: s[DbConstants.colPhotoPath] as String?,
      played: s[DbConstants.colPlayed] as int,
      won: s[DbConstants.colWon] as int,
      drawn: s[DbConstants.colDrawn] as int,
      lost: s[DbConstants.colLost] as int,
      goalsFor: s[DbConstants.colGoalsFor] as int,
      goalsAgainst: s[DbConstants.colGoalsAgainst] as int,
      goalDiff: s[DbConstants.colGoalDiff] as int,
      points: s[DbConstants.colPoints] as int,
    )).toList();
  }
}
