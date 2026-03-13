import 'package:freezed_annotation/freezed_annotation.dart';

part 'round.freezed.dart';
part 'round.g.dart';

@freezed
class Round with _$Round {
  const factory Round({
    required String id,
    required String tournamentId,
    required int roundNumber,
    required String label,
    required int leg,
    required bool isCompleted,
  }) = _Round;

  factory Round.fromJson(Map<String, dynamic> json) => _$RoundFromJson(json);
}

extension RoundMapper on Round {
  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'tournament_id': tournamentId,
      'round_number': roundNumber,
      'label': label,
      'leg': leg,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  static Round fromDbMap(Map<String, dynamic> map) {
    return Round(
      id: map['id'] as String,
      tournamentId: map['tournament_id'] as String,
      roundNumber: map['round_number'] as int,
      label: map['label'] as String,
      leg: map['leg'] as int,
      isCompleted: (map['is_completed'] as int) == 1,
    );
  }
}
