import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/database/db_constants.dart';

class BackupService {
  final DatabaseHelper _dbHelper;

  BackupService(this._dbHelper);

  Future<void> exportTournament(String tournamentId) async {
    final db = await _dbHelper.database;
    
    final tMaps = await db.query(DbConstants.tableTournaments, where: 'id = ?', whereArgs: [tournamentId]);
    if (tMaps.isEmpty) throw Exception('Tournament not found');
    
    final teams = await db.query(DbConstants.tableTeams, where: 'tournament_id = ?', whereArgs: [tournamentId]);
    final rounds = await db.query(DbConstants.tableRounds, where: 'tournament_id = ?', whereArgs: [tournamentId]);
    final matches = await db.query(DbConstants.tableMatches, where: 'tournament_id = ?', whereArgs: [tournamentId]);
    final standings = await db.query(DbConstants.tableStandings, where: 'tournament_id = ?', whereArgs: [tournamentId]);

    final Map<String, dynamic> exportData = {
      'export_version': 2,
      'exported_at': DateTime.now().toIso8601String(),
      'tournament': tMaps.first,
      'teams': teams,
      'rounds': rounds,
      'matches': matches,
      'standings': standings,
    };

    final jsonString = jsonEncode(exportData);
    
    final docDir = await getApplicationDocumentsDirectory();
    final file = File(join(docDir.path, 'nsl_backup_\$tournamentId.json'));
    await file.writeAsString(jsonString);

    await Share.shareXFiles([XFile(file.path)], text: 'Newtronic Super League Backup');
  }

  Future<void> importTournament(String jsonString) async {
    final Map<String, dynamic> data = jsonDecode(jsonString);
    final int version = data['export_version'] ?? 1;
    if (version != 2) throw Exception('Unsupported export version');

    final tMap = data['tournament'] as Map<String, dynamic>;
    final teams = List<Map<String, dynamic>>.from(data['teams'] ?? []);
    final rounds = List<Map<String, dynamic>>.from(data['rounds'] ?? []);
    final matches = List<Map<String, dynamic>>.from(data['matches'] ?? []);
    final standings = List<Map<String, dynamic>>.from(data['standings'] ?? []);

    final db = await _dbHelper.database;
    
    await db.transaction((txn) async {
      // 1. Insert Tournament
      await txn.insert(DbConstants.tableTournaments, tMap, conflictAlgorithm: ConflictAlgorithm.replace);

      // 2. Insert Teams (nullifying missing photos)
      for (var team in teams) {
        final photoPath = team[DbConstants.colPhotoPath] as String?;
        if (photoPath != null) {
          final f = File(photoPath);
          if (!await f.exists()) {
            team[DbConstants.colPhotoPath] = null;
          }
        }
        await txn.insert(DbConstants.tableTeams, team, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // 3. Insert Rounds
      for (var r in rounds) {
         await txn.insert(DbConstants.tableRounds, r, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // 4. Insert Matches
      for (var m in matches) {
         await txn.insert(DbConstants.tableMatches, m, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // 5. Insert Standings
      for (var s in standings) {
         await txn.insert(DbConstants.tableStandings, s, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }
}
