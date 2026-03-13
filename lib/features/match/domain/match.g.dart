// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Match _$MatchFromJson(Map<String, dynamic> json) => _Match(
  id: json['id'] as String,
  tournamentId: json['tournamentId'] as String,
  roundId: json['roundId'] as String,
  homeTeamId: json['homeTeamId'] as String,
  awayTeamId: json['awayTeamId'] as String,
  homeScore: (json['homeScore'] as num?)?.toInt(),
  awayScore: (json['awayScore'] as num?)?.toInt(),
  leg: (json['leg'] as num).toInt(),
  firstLegMatchId: json['firstLegMatchId'] as String?,
  forcedWinnerId: json['forcedWinnerId'] as String?,
  status: $enumDecode(_$MatchStatusEnumMap, json['status']),
  playedAt: json['playedAt'] == null
      ? null
      : DateTime.parse(json['playedAt'] as String),
);

Map<String, dynamic> _$MatchToJson(_Match instance) => <String, dynamic>{
  'id': instance.id,
  'tournamentId': instance.tournamentId,
  'roundId': instance.roundId,
  'homeTeamId': instance.homeTeamId,
  'awayTeamId': instance.awayTeamId,
  'homeScore': instance.homeScore,
  'awayScore': instance.awayScore,
  'leg': instance.leg,
  'firstLegMatchId': instance.firstLegMatchId,
  'forcedWinnerId': instance.forcedWinnerId,
  'status': _$MatchStatusEnumMap[instance.status]!,
  'playedAt': instance.playedAt?.toIso8601String(),
};

const _$MatchStatusEnumMap = {
  MatchStatus.pending: 'pending',
  MatchStatus.played: 'played',
};
