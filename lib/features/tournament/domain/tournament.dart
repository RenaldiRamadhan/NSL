import 'package:freezed_annotation/freezed_annotation.dart';

part 'tournament.freezed.dart';
part 'tournament.g.dart';

enum TournamentType {
  @JsonValue('league')
  league,
  @JsonValue('cup')
  cup
}

enum TournamentStatus {
  @JsonValue('setup')
  setup,
  @JsonValue('active')
  active,
  @JsonValue('finished')
  finished
}

@freezed
class Tournament with _$Tournament {
  const factory Tournament({
    required String id,
    required String name,
    required TournamentType type,
    required bool homeAway,
    required TournamentStatus status,
    required int winPoints,
    required int drawPoints,
    required int lossPoints,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Tournament;

  factory Tournament.fromJson(Map<String, dynamic> json) =>
      _$TournamentFromJson(json);
}

extension TournamentMapper on Tournament {
  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'name': name,
      'type': type == TournamentType.league ? 'league' : 'cup',
      'home_away': homeAway ? 1 : 0,
      'status': status == TournamentStatus.setup
          ? 'setup'
          : status == TournamentStatus.active
              ? 'active'
              : 'finished',
      'win_pts': winPoints,
      'draw_pts': drawPoints,
      'loss_pts': lossPoints,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static Tournament fromDbMap(Map<String, dynamic> map) {
    return Tournament(
      id: map['id'] as String,
      name: map['name'] as String,
      type: map['type'] == 'league' ? TournamentType.league : TournamentType.cup,
      homeAway: (map['home_away'] as int) == 1,
      status: map['status'] == 'setup'
          ? TournamentStatus.setup
          : map['status'] == 'active'
              ? TournamentStatus.active
              : TournamentStatus.finished,
      winPoints: map['win_pts'] as int,
      drawPoints: map['draw_pts'] as int,
      lossPoints: map['loss_pts'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
