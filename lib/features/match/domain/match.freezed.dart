// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Match {

 String get id; String get tournamentId; String get roundId; String get homeTeamId; String get awayTeamId; int? get homeScore; int? get awayScore; int get leg; String? get firstLegMatchId; String? get forcedWinnerId; MatchStatus get status; DateTime? get playedAt;
/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchCopyWith<Match> get copyWith => _$MatchCopyWithImpl<Match>(this as Match, _$identity);

  /// Serializes this Match to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Match&&(identical(other.id, id) || other.id == id)&&(identical(other.tournamentId, tournamentId) || other.tournamentId == tournamentId)&&(identical(other.roundId, roundId) || other.roundId == roundId)&&(identical(other.homeTeamId, homeTeamId) || other.homeTeamId == homeTeamId)&&(identical(other.awayTeamId, awayTeamId) || other.awayTeamId == awayTeamId)&&(identical(other.homeScore, homeScore) || other.homeScore == homeScore)&&(identical(other.awayScore, awayScore) || other.awayScore == awayScore)&&(identical(other.leg, leg) || other.leg == leg)&&(identical(other.firstLegMatchId, firstLegMatchId) || other.firstLegMatchId == firstLegMatchId)&&(identical(other.forcedWinnerId, forcedWinnerId) || other.forcedWinnerId == forcedWinnerId)&&(identical(other.status, status) || other.status == status)&&(identical(other.playedAt, playedAt) || other.playedAt == playedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tournamentId,roundId,homeTeamId,awayTeamId,homeScore,awayScore,leg,firstLegMatchId,forcedWinnerId,status,playedAt);

@override
String toString() {
  return 'Match(id: $id, tournamentId: $tournamentId, roundId: $roundId, homeTeamId: $homeTeamId, awayTeamId: $awayTeamId, homeScore: $homeScore, awayScore: $awayScore, leg: $leg, firstLegMatchId: $firstLegMatchId, forcedWinnerId: $forcedWinnerId, status: $status, playedAt: $playedAt)';
}


}

/// @nodoc
abstract mixin class $MatchCopyWith<$Res>  {
  factory $MatchCopyWith(Match value, $Res Function(Match) _then) = _$MatchCopyWithImpl;
@useResult
$Res call({
 String id, String tournamentId, String roundId, String homeTeamId, String awayTeamId, int? homeScore, int? awayScore, int leg, String? firstLegMatchId, String? forcedWinnerId, MatchStatus status, DateTime? playedAt
});




}
/// @nodoc
class _$MatchCopyWithImpl<$Res>
    implements $MatchCopyWith<$Res> {
  _$MatchCopyWithImpl(this._self, this._then);

  final Match _self;
  final $Res Function(Match) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tournamentId = null,Object? roundId = null,Object? homeTeamId = null,Object? awayTeamId = null,Object? homeScore = freezed,Object? awayScore = freezed,Object? leg = null,Object? firstLegMatchId = freezed,Object? forcedWinnerId = freezed,Object? status = null,Object? playedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tournamentId: null == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String,roundId: null == roundId ? _self.roundId : roundId // ignore: cast_nullable_to_non_nullable
as String,homeTeamId: null == homeTeamId ? _self.homeTeamId : homeTeamId // ignore: cast_nullable_to_non_nullable
as String,awayTeamId: null == awayTeamId ? _self.awayTeamId : awayTeamId // ignore: cast_nullable_to_non_nullable
as String,homeScore: freezed == homeScore ? _self.homeScore : homeScore // ignore: cast_nullable_to_non_nullable
as int?,awayScore: freezed == awayScore ? _self.awayScore : awayScore // ignore: cast_nullable_to_non_nullable
as int?,leg: null == leg ? _self.leg : leg // ignore: cast_nullable_to_non_nullable
as int,firstLegMatchId: freezed == firstLegMatchId ? _self.firstLegMatchId : firstLegMatchId // ignore: cast_nullable_to_non_nullable
as String?,forcedWinnerId: freezed == forcedWinnerId ? _self.forcedWinnerId : forcedWinnerId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus,playedAt: freezed == playedAt ? _self.playedAt : playedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Match].
extension MatchPatterns on Match {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Match value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Match value)  $default,){
final _that = this;
switch (_that) {
case _Match():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Match value)?  $default,){
final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tournamentId,  String roundId,  String homeTeamId,  String awayTeamId,  int? homeScore,  int? awayScore,  int leg,  String? firstLegMatchId,  String? forcedWinnerId,  MatchStatus status,  DateTime? playedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that.id,_that.tournamentId,_that.roundId,_that.homeTeamId,_that.awayTeamId,_that.homeScore,_that.awayScore,_that.leg,_that.firstLegMatchId,_that.forcedWinnerId,_that.status,_that.playedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tournamentId,  String roundId,  String homeTeamId,  String awayTeamId,  int? homeScore,  int? awayScore,  int leg,  String? firstLegMatchId,  String? forcedWinnerId,  MatchStatus status,  DateTime? playedAt)  $default,) {final _that = this;
switch (_that) {
case _Match():
return $default(_that.id,_that.tournamentId,_that.roundId,_that.homeTeamId,_that.awayTeamId,_that.homeScore,_that.awayScore,_that.leg,_that.firstLegMatchId,_that.forcedWinnerId,_that.status,_that.playedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tournamentId,  String roundId,  String homeTeamId,  String awayTeamId,  int? homeScore,  int? awayScore,  int leg,  String? firstLegMatchId,  String? forcedWinnerId,  MatchStatus status,  DateTime? playedAt)?  $default,) {final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that.id,_that.tournamentId,_that.roundId,_that.homeTeamId,_that.awayTeamId,_that.homeScore,_that.awayScore,_that.leg,_that.firstLegMatchId,_that.forcedWinnerId,_that.status,_that.playedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Match implements Match {
  const _Match({required this.id, required this.tournamentId, required this.roundId, required this.homeTeamId, required this.awayTeamId, this.homeScore, this.awayScore, required this.leg, this.firstLegMatchId, this.forcedWinnerId, required this.status, this.playedAt});
  factory _Match.fromJson(Map<String, dynamic> json) => _$MatchFromJson(json);

@override final  String id;
@override final  String tournamentId;
@override final  String roundId;
@override final  String homeTeamId;
@override final  String awayTeamId;
@override final  int? homeScore;
@override final  int? awayScore;
@override final  int leg;
@override final  String? firstLegMatchId;
@override final  String? forcedWinnerId;
@override final  MatchStatus status;
@override final  DateTime? playedAt;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchCopyWith<_Match> get copyWith => __$MatchCopyWithImpl<_Match>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Match&&(identical(other.id, id) || other.id == id)&&(identical(other.tournamentId, tournamentId) || other.tournamentId == tournamentId)&&(identical(other.roundId, roundId) || other.roundId == roundId)&&(identical(other.homeTeamId, homeTeamId) || other.homeTeamId == homeTeamId)&&(identical(other.awayTeamId, awayTeamId) || other.awayTeamId == awayTeamId)&&(identical(other.homeScore, homeScore) || other.homeScore == homeScore)&&(identical(other.awayScore, awayScore) || other.awayScore == awayScore)&&(identical(other.leg, leg) || other.leg == leg)&&(identical(other.firstLegMatchId, firstLegMatchId) || other.firstLegMatchId == firstLegMatchId)&&(identical(other.forcedWinnerId, forcedWinnerId) || other.forcedWinnerId == forcedWinnerId)&&(identical(other.status, status) || other.status == status)&&(identical(other.playedAt, playedAt) || other.playedAt == playedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,tournamentId,roundId,homeTeamId,awayTeamId,homeScore,awayScore,leg,firstLegMatchId,forcedWinnerId,status,playedAt);

@override
String toString() {
  return 'Match(id: $id, tournamentId: $tournamentId, roundId: $roundId, homeTeamId: $homeTeamId, awayTeamId: $awayTeamId, homeScore: $homeScore, awayScore: $awayScore, leg: $leg, firstLegMatchId: $firstLegMatchId, forcedWinnerId: $forcedWinnerId, status: $status, playedAt: $playedAt)';
}


}

/// @nodoc
abstract mixin class _$MatchCopyWith<$Res> implements $MatchCopyWith<$Res> {
  factory _$MatchCopyWith(_Match value, $Res Function(_Match) _then) = __$MatchCopyWithImpl;
@override @useResult
$Res call({
 String id, String tournamentId, String roundId, String homeTeamId, String awayTeamId, int? homeScore, int? awayScore, int leg, String? firstLegMatchId, String? forcedWinnerId, MatchStatus status, DateTime? playedAt
});




}
/// @nodoc
class __$MatchCopyWithImpl<$Res>
    implements _$MatchCopyWith<$Res> {
  __$MatchCopyWithImpl(this._self, this._then);

  final _Match _self;
  final $Res Function(_Match) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tournamentId = null,Object? roundId = null,Object? homeTeamId = null,Object? awayTeamId = null,Object? homeScore = freezed,Object? awayScore = freezed,Object? leg = null,Object? firstLegMatchId = freezed,Object? forcedWinnerId = freezed,Object? status = null,Object? playedAt = freezed,}) {
  return _then(_Match(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tournamentId: null == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String,roundId: null == roundId ? _self.roundId : roundId // ignore: cast_nullable_to_non_nullable
as String,homeTeamId: null == homeTeamId ? _self.homeTeamId : homeTeamId // ignore: cast_nullable_to_non_nullable
as String,awayTeamId: null == awayTeamId ? _self.awayTeamId : awayTeamId // ignore: cast_nullable_to_non_nullable
as String,homeScore: freezed == homeScore ? _self.homeScore : homeScore // ignore: cast_nullable_to_non_nullable
as int?,awayScore: freezed == awayScore ? _self.awayScore : awayScore // ignore: cast_nullable_to_non_nullable
as int?,leg: null == leg ? _self.leg : leg // ignore: cast_nullable_to_non_nullable
as int,firstLegMatchId: freezed == firstLegMatchId ? _self.firstLegMatchId : firstLegMatchId // ignore: cast_nullable_to_non_nullable
as String?,forcedWinnerId: freezed == forcedWinnerId ? _self.forcedWinnerId : forcedWinnerId // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MatchStatus,playedAt: freezed == playedAt ? _self.playedAt : playedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
