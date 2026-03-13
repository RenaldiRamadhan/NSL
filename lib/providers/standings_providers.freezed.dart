// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'standings_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Standing {

 String get id; String get tournamentId; String get teamId; String get teamName; String? get teamPhotoPath; int get played; int get won; int get drawn; int get lost; int get goalsFor; int get goalsAgainst; int get goalDiff; int get points;
/// Create a copy of Standing
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StandingCopyWith<Standing> get copyWith => _$StandingCopyWithImpl<Standing>(this as Standing, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Standing&&(identical(other.id, id) || other.id == id)&&(identical(other.tournamentId, tournamentId) || other.tournamentId == tournamentId)&&(identical(other.teamId, teamId) || other.teamId == teamId)&&(identical(other.teamName, teamName) || other.teamName == teamName)&&(identical(other.teamPhotoPath, teamPhotoPath) || other.teamPhotoPath == teamPhotoPath)&&(identical(other.played, played) || other.played == played)&&(identical(other.won, won) || other.won == won)&&(identical(other.drawn, drawn) || other.drawn == drawn)&&(identical(other.lost, lost) || other.lost == lost)&&(identical(other.goalsFor, goalsFor) || other.goalsFor == goalsFor)&&(identical(other.goalsAgainst, goalsAgainst) || other.goalsAgainst == goalsAgainst)&&(identical(other.goalDiff, goalDiff) || other.goalDiff == goalDiff)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode => Object.hash(runtimeType,id,tournamentId,teamId,teamName,teamPhotoPath,played,won,drawn,lost,goalsFor,goalsAgainst,goalDiff,points);

@override
String toString() {
  return 'Standing(id: $id, tournamentId: $tournamentId, teamId: $teamId, teamName: $teamName, teamPhotoPath: $teamPhotoPath, played: $played, won: $won, drawn: $drawn, lost: $lost, goalsFor: $goalsFor, goalsAgainst: $goalsAgainst, goalDiff: $goalDiff, points: $points)';
}


}

/// @nodoc
abstract mixin class $StandingCopyWith<$Res>  {
  factory $StandingCopyWith(Standing value, $Res Function(Standing) _then) = _$StandingCopyWithImpl;
@useResult
$Res call({
 String id, String tournamentId, String teamId, String teamName, String? teamPhotoPath, int played, int won, int drawn, int lost, int goalsFor, int goalsAgainst, int goalDiff, int points
});




}
/// @nodoc
class _$StandingCopyWithImpl<$Res>
    implements $StandingCopyWith<$Res> {
  _$StandingCopyWithImpl(this._self, this._then);

  final Standing _self;
  final $Res Function(Standing) _then;

/// Create a copy of Standing
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? tournamentId = null,Object? teamId = null,Object? teamName = null,Object? teamPhotoPath = freezed,Object? played = null,Object? won = null,Object? drawn = null,Object? lost = null,Object? goalsFor = null,Object? goalsAgainst = null,Object? goalDiff = null,Object? points = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tournamentId: null == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String,teamId: null == teamId ? _self.teamId : teamId // ignore: cast_nullable_to_non_nullable
as String,teamName: null == teamName ? _self.teamName : teamName // ignore: cast_nullable_to_non_nullable
as String,teamPhotoPath: freezed == teamPhotoPath ? _self.teamPhotoPath : teamPhotoPath // ignore: cast_nullable_to_non_nullable
as String?,played: null == played ? _self.played : played // ignore: cast_nullable_to_non_nullable
as int,won: null == won ? _self.won : won // ignore: cast_nullable_to_non_nullable
as int,drawn: null == drawn ? _self.drawn : drawn // ignore: cast_nullable_to_non_nullable
as int,lost: null == lost ? _self.lost : lost // ignore: cast_nullable_to_non_nullable
as int,goalsFor: null == goalsFor ? _self.goalsFor : goalsFor // ignore: cast_nullable_to_non_nullable
as int,goalsAgainst: null == goalsAgainst ? _self.goalsAgainst : goalsAgainst // ignore: cast_nullable_to_non_nullable
as int,goalDiff: null == goalDiff ? _self.goalDiff : goalDiff // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Standing].
extension StandingPatterns on Standing {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Standing value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Standing() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Standing value)  $default,){
final _that = this;
switch (_that) {
case _Standing():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Standing value)?  $default,){
final _that = this;
switch (_that) {
case _Standing() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String tournamentId,  String teamId,  String teamName,  String? teamPhotoPath,  int played,  int won,  int drawn,  int lost,  int goalsFor,  int goalsAgainst,  int goalDiff,  int points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Standing() when $default != null:
return $default(_that.id,_that.tournamentId,_that.teamId,_that.teamName,_that.teamPhotoPath,_that.played,_that.won,_that.drawn,_that.lost,_that.goalsFor,_that.goalsAgainst,_that.goalDiff,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String tournamentId,  String teamId,  String teamName,  String? teamPhotoPath,  int played,  int won,  int drawn,  int lost,  int goalsFor,  int goalsAgainst,  int goalDiff,  int points)  $default,) {final _that = this;
switch (_that) {
case _Standing():
return $default(_that.id,_that.tournamentId,_that.teamId,_that.teamName,_that.teamPhotoPath,_that.played,_that.won,_that.drawn,_that.lost,_that.goalsFor,_that.goalsAgainst,_that.goalDiff,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String tournamentId,  String teamId,  String teamName,  String? teamPhotoPath,  int played,  int won,  int drawn,  int lost,  int goalsFor,  int goalsAgainst,  int goalDiff,  int points)?  $default,) {final _that = this;
switch (_that) {
case _Standing() when $default != null:
return $default(_that.id,_that.tournamentId,_that.teamId,_that.teamName,_that.teamPhotoPath,_that.played,_that.won,_that.drawn,_that.lost,_that.goalsFor,_that.goalsAgainst,_that.goalDiff,_that.points);case _:
  return null;

}
}

}

/// @nodoc


class _Standing implements Standing {
  const _Standing({required this.id, required this.tournamentId, required this.teamId, required this.teamName, this.teamPhotoPath, required this.played, required this.won, required this.drawn, required this.lost, required this.goalsFor, required this.goalsAgainst, required this.goalDiff, required this.points});
  

@override final  String id;
@override final  String tournamentId;
@override final  String teamId;
@override final  String teamName;
@override final  String? teamPhotoPath;
@override final  int played;
@override final  int won;
@override final  int drawn;
@override final  int lost;
@override final  int goalsFor;
@override final  int goalsAgainst;
@override final  int goalDiff;
@override final  int points;

/// Create a copy of Standing
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StandingCopyWith<_Standing> get copyWith => __$StandingCopyWithImpl<_Standing>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Standing&&(identical(other.id, id) || other.id == id)&&(identical(other.tournamentId, tournamentId) || other.tournamentId == tournamentId)&&(identical(other.teamId, teamId) || other.teamId == teamId)&&(identical(other.teamName, teamName) || other.teamName == teamName)&&(identical(other.teamPhotoPath, teamPhotoPath) || other.teamPhotoPath == teamPhotoPath)&&(identical(other.played, played) || other.played == played)&&(identical(other.won, won) || other.won == won)&&(identical(other.drawn, drawn) || other.drawn == drawn)&&(identical(other.lost, lost) || other.lost == lost)&&(identical(other.goalsFor, goalsFor) || other.goalsFor == goalsFor)&&(identical(other.goalsAgainst, goalsAgainst) || other.goalsAgainst == goalsAgainst)&&(identical(other.goalDiff, goalDiff) || other.goalDiff == goalDiff)&&(identical(other.points, points) || other.points == points));
}


@override
int get hashCode => Object.hash(runtimeType,id,tournamentId,teamId,teamName,teamPhotoPath,played,won,drawn,lost,goalsFor,goalsAgainst,goalDiff,points);

@override
String toString() {
  return 'Standing(id: $id, tournamentId: $tournamentId, teamId: $teamId, teamName: $teamName, teamPhotoPath: $teamPhotoPath, played: $played, won: $won, drawn: $drawn, lost: $lost, goalsFor: $goalsFor, goalsAgainst: $goalsAgainst, goalDiff: $goalDiff, points: $points)';
}


}

/// @nodoc
abstract mixin class _$StandingCopyWith<$Res> implements $StandingCopyWith<$Res> {
  factory _$StandingCopyWith(_Standing value, $Res Function(_Standing) _then) = __$StandingCopyWithImpl;
@override @useResult
$Res call({
 String id, String tournamentId, String teamId, String teamName, String? teamPhotoPath, int played, int won, int drawn, int lost, int goalsFor, int goalsAgainst, int goalDiff, int points
});




}
/// @nodoc
class __$StandingCopyWithImpl<$Res>
    implements _$StandingCopyWith<$Res> {
  __$StandingCopyWithImpl(this._self, this._then);

  final _Standing _self;
  final $Res Function(_Standing) _then;

/// Create a copy of Standing
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? tournamentId = null,Object? teamId = null,Object? teamName = null,Object? teamPhotoPath = freezed,Object? played = null,Object? won = null,Object? drawn = null,Object? lost = null,Object? goalsFor = null,Object? goalsAgainst = null,Object? goalDiff = null,Object? points = null,}) {
  return _then(_Standing(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,tournamentId: null == tournamentId ? _self.tournamentId : tournamentId // ignore: cast_nullable_to_non_nullable
as String,teamId: null == teamId ? _self.teamId : teamId // ignore: cast_nullable_to_non_nullable
as String,teamName: null == teamName ? _self.teamName : teamName // ignore: cast_nullable_to_non_nullable
as String,teamPhotoPath: freezed == teamPhotoPath ? _self.teamPhotoPath : teamPhotoPath // ignore: cast_nullable_to_non_nullable
as String?,played: null == played ? _self.played : played // ignore: cast_nullable_to_non_nullable
as int,won: null == won ? _self.won : won // ignore: cast_nullable_to_non_nullable
as int,drawn: null == drawn ? _self.drawn : drawn // ignore: cast_nullable_to_non_nullable
as int,lost: null == lost ? _self.lost : lost // ignore: cast_nullable_to_non_nullable
as int,goalsFor: null == goalsFor ? _self.goalsFor : goalsFor // ignore: cast_nullable_to_non_nullable
as int,goalsAgainst: null == goalsAgainst ? _self.goalsAgainst : goalsAgainst // ignore: cast_nullable_to_non_nullable
as int,goalDiff: null == goalDiff ? _self.goalDiff : goalDiff // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
