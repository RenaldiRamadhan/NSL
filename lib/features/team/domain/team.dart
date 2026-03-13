import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:io';

part 'team.freezed.dart';
part 'team.g.dart';

@freezed
class Team with _$Team {
  const factory Team({
    required String id,
    required String tournamentId,
    required String name,
    String? photoPath,
    int? seed,
  }) = _Team;

  factory Team.fromJson(Map<String, dynamic> json) => _$TeamFromJson(json);
}

extension TeamX on Team {
  bool get hasPhoto => photoPath != null;
  File? get photoFile => photoPath != null ? File(photoPath!) : null;

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'tournament_id': tournamentId,
      'name': name,
      'photo_path': photoPath,
      'seed': seed,
    };
  }

  static Team fromDbMap(Map<String, dynamic> map) {
    return Team(
      id: map['id'] as String,
      tournamentId: map['tournament_id'] as String,
      name: map['name'] as String,
      photoPath: map['photo_path'] as String?,
      seed: map['seed'] as int?,
    );
  }
}
