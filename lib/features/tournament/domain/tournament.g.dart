// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tournament.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Tournament _$TournamentFromJson(Map<String, dynamic> json) => _Tournament(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(_$TournamentTypeEnumMap, json['type']),
  homeAway: json['homeAway'] as bool,
  status: $enumDecode(_$TournamentStatusEnumMap, json['status']),
  winPoints: (json['winPoints'] as num).toInt(),
  drawPoints: (json['drawPoints'] as num).toInt(),
  lossPoints: (json['lossPoints'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$TournamentToJson(_Tournament instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$TournamentTypeEnumMap[instance.type]!,
      'homeAway': instance.homeAway,
      'status': _$TournamentStatusEnumMap[instance.status]!,
      'winPoints': instance.winPoints,
      'drawPoints': instance.drawPoints,
      'lossPoints': instance.lossPoints,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$TournamentTypeEnumMap = {
  TournamentType.league: 'league',
  TournamentType.cup: 'cup',
};

const _$TournamentStatusEnumMap = {
  TournamentStatus.setup: 'setup',
  TournamentStatus.active: 'active',
  TournamentStatus.finished: 'finished',
};
