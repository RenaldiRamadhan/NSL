// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Team _$TeamFromJson(Map<String, dynamic> json) => _Team(
  id: json['id'] as String,
  tournamentId: json['tournamentId'] as String,
  name: json['name'] as String,
  photoPath: json['photoPath'] as String?,
  seed: (json['seed'] as num?)?.toInt(),
);

Map<String, dynamic> _$TeamToJson(_Team instance) => <String, dynamic>{
  'id': instance.id,
  'tournamentId': instance.tournamentId,
  'name': instance.name,
  'photoPath': instance.photoPath,
  'seed': instance.seed,
};
