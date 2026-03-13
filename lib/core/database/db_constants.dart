// lib/core/database/db_constants.dart

class DbConstants {
  static const String databaseName = 'nsl_data.db';
  static const int databaseVersion = 1;

  // Tables
  static const String tableTournaments = 'tournaments';
  static const String tableTeams = 'teams';
  static const String tableRounds = 'rounds';
  static const String tableMatches = 'matches';
  static const String tableStandings = 'standings';

  // Tournaments columns
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colType = 'type';
  static const String colHomeAway = 'home_away';
  static const String colStatus = 'status';
  static const String colWinPts = 'win_pts';
  static const String colDrawPts = 'draw_pts';
  static const String colLossPts = 'loss_pts';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';

  // Teams columns
  static const String colTournamentId = 'tournament_id';
  // colName
  static const String colPhotoPath = 'photo_path';
  static const String colSeed = 'seed';

  // Rounds columns
  static const String colRoundNumber = 'round_number';
  static const String colLabel = 'label';
  static const String colLeg = 'leg';
  static const String colIsCompleted = 'is_completed';

  // Matches columns
  static const String colRoundId = 'round_id';
  static const String colHomeTeamId = 'home_team_id';
  static const String colAwayTeamId = 'away_team_id';
  static const String colHomeScore = 'home_score';
  static const String colAwayScore = 'away_score';
  // colLeg
  static const String colFirstLegMatchId = 'first_leg_match_id';
  // colStatus
  static const String colPlayedAt = 'played_at';
  static const String colForcedWinnerId = 'forced_winner_id';

  // Standings columns
  // id, tournament_id
  static const String colTeamId = 'team_id';
  static const String colPlayed = 'played';
  static const String colWon = 'won';
  static const String colDrawn = 'drawn';
  static const String colLost = 'lost';
  static const String colGoalsFor = 'goals_for';
  static const String colGoalsAgainst = 'goals_against';
  static const String colGoalDiff = 'goal_diff';
  static const String colPoints = 'points';
}
