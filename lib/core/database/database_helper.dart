import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'db_constants.dart';

class DatabaseHelper {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), DbConstants.databaseName),
      version: DbConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbConstants.tableTournaments} (
        ${DbConstants.colId} TEXT PRIMARY KEY,
        ${DbConstants.colName} TEXT NOT NULL,
        ${DbConstants.colType} TEXT NOT NULL,
        ${DbConstants.colHomeAway} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colStatus} TEXT NOT NULL DEFAULT 'SETUP',
        ${DbConstants.colWinPts} INTEGER NOT NULL DEFAULT 3,
        ${DbConstants.colDrawPts} INTEGER NOT NULL DEFAULT 1,
        ${DbConstants.colLossPts} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colCreatedAt} TEXT NOT NULL,
        ${DbConstants.colUpdatedAt} TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableTeams} (
        ${DbConstants.colId} TEXT PRIMARY KEY,
        ${DbConstants.colTournamentId} TEXT NOT NULL REFERENCES ${DbConstants.tableTournaments}(${DbConstants.colId}) ON DELETE CASCADE,
        ${DbConstants.colName} TEXT NOT NULL,
        ${DbConstants.colPhotoPath} TEXT,
        ${DbConstants.colSeed} INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableRounds} (
        ${DbConstants.colId} TEXT PRIMARY KEY,
        ${DbConstants.colTournamentId} TEXT NOT NULL REFERENCES ${DbConstants.tableTournaments}(${DbConstants.colId}) ON DELETE CASCADE,
        ${DbConstants.colRoundNumber} INTEGER NOT NULL,
        ${DbConstants.colLabel} TEXT NOT NULL,
        ${DbConstants.colLeg} INTEGER NOT NULL DEFAULT 1,
        ${DbConstants.colIsCompleted} INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableMatches} (
        ${DbConstants.colId} TEXT PRIMARY KEY,
        ${DbConstants.colTournamentId} TEXT NOT NULL REFERENCES ${DbConstants.tableTournaments}(${DbConstants.colId}) ON DELETE CASCADE,
        ${DbConstants.colRoundId} TEXT NOT NULL REFERENCES ${DbConstants.tableRounds}(${DbConstants.colId}) ON DELETE CASCADE,
        ${DbConstants.colHomeTeamId} TEXT NOT NULL REFERENCES ${DbConstants.tableTeams}(${DbConstants.colId}),
        ${DbConstants.colAwayTeamId} TEXT NOT NULL REFERENCES ${DbConstants.tableTeams}(${DbConstants.colId}),
        ${DbConstants.colHomeScore} INTEGER,
        ${DbConstants.colAwayScore} INTEGER,
        ${DbConstants.colLeg} INTEGER NOT NULL DEFAULT 1,
        ${DbConstants.colFirstLegMatchId} TEXT,
        ${DbConstants.colStatus} TEXT NOT NULL DEFAULT 'PENDING',
        ${DbConstants.colPlayedAt} TEXT,
        ${DbConstants.colForcedWinnerId} TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableStandings} (
        ${DbConstants.colId} TEXT PRIMARY KEY,
        ${DbConstants.colTournamentId} TEXT NOT NULL REFERENCES ${DbConstants.tableTournaments}(${DbConstants.colId}) ON DELETE CASCADE,
        ${DbConstants.colTeamId} TEXT NOT NULL REFERENCES ${DbConstants.tableTeams}(${DbConstants.colId}),
        ${DbConstants.colPlayed} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colWon} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colDrawn} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colLost} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colGoalsFor} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colGoalsAgainst} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colGoalDiff} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colPoints} INTEGER NOT NULL DEFAULT 0,
        UNIQUE(${DbConstants.colTournamentId}, ${DbConstants.colTeamId})
      )
    ''');

    // Indexes
    await db.execute('CREATE INDEX idx_teams_tournament ON ${DbConstants.tableTeams}(${DbConstants.colTournamentId})');
    await db.execute('CREATE INDEX idx_rounds_tournament ON ${DbConstants.tableRounds}(${DbConstants.colTournamentId})');
    await db.execute('CREATE INDEX idx_matches_tournament ON ${DbConstants.tableMatches}(${DbConstants.colTournamentId})');
    await db.execute('CREATE INDEX idx_matches_round ON ${DbConstants.tableMatches}(${DbConstants.colRoundId})');
    await db.execute('CREATE INDEX idx_standings_pts ON ${DbConstants.tableStandings}(${DbConstants.colTournamentId}, ${DbConstants.colPoints} DESC)');

    // Ensure team_photos directory exists on first launch
    final dir = Directory(join((await getApplicationDocumentsDirectory()).path, 'team_photos'));
    await dir.create(recursive: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle migrations
  }
}
