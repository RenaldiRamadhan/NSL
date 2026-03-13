// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'round.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Round _$RoundFromJson(Map<String, dynamic> json) => _Round(
  id: json['id'] as String,
  tournamentId: json['tournamentId'] as String,
  roundNumber: (json['roundNumber'] as num).toInt(),
  label: json['label'] as String,
  leg: (json['leg'] as num).toInt(),
  isCompleted: json['isCompleted'] as bool,
);

Map<String, dynamic> _$RoundToJson(_Round instance) => <String, dynamic>{
  'id': instance.id,
  'tournamentId': instance.tournamentId,
  'roundNumber': instance.roundNumber,
  'label': instance.label,
  'leg': instance.leg,
  'isCompleted': instance.isCompleted,
};
