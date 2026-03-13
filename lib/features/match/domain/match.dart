import 'package:freezed_annotation/freezed_annotation.dart';

part 'match.freezed.dart';
part 'match.g.dart';

enum MatchStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('played')
  played
}

@freezed
class Match with _$Match {
  const factory Match({
    required String id,
    required String tournamentId,
    required String roundId,
    required String homeTeamId,
    required String awayTeamId,
    int? homeScore,
    int? awayScore,
    required int leg,
    String? firstLegMatchId,
    String? forcedWinnerId,
    required MatchStatus status,
    DateTime? playedAt,
  }) = _Match;

  factory Match.fromJson(Map<String, dynamic> json) => _$MatchFromJson(json);
}

extension MatchMapper on Match {
  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'tournament_id': tournamentId,
      'round_id': roundId,
      'home_team_id': homeTeamId,
      'away_team_id': awayTeamId,
      'home_score': homeScore,
      'away_score': awayScore,
      'leg': leg,
      'first_leg_match_id': firstLegMatchId,
      'forced_winner_id': forcedWinnerId,
      'status': status == MatchStatus.pending ? 'pending' : 'played',
      'played_at': playedAt?.toIso8601String(),
    };
  }

  static Match fromDbMap(Map<String, dynamic> map) {
    return Match(
      id: map['id'] as String,
      tournamentId: map['tournament_id'] as String,
      roundId: map['round_id'] as String,
      homeTeamId: map['home_team_id'] as String,
      awayTeamId: map['away_team_id'] as String,
      homeScore: map['home_score'] as int?,
      awayScore: map['away_score'] as int?,
      leg: map['leg'] as int,
      firstLegMatchId: map['first_leg_match_id'] as String?,
      forcedWinnerId: map['forced_winner_id'] as String?,
      status: map['status'] == 'pending' ? MatchStatus.pending : MatchStatus.played,
      playedAt: map['played_at'] != null ? DateTime.parse(map['played_at'] as String) : null,
    );
  }
}
