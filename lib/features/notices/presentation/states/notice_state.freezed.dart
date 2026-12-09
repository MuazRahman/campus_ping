// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeState {

 NoticeStatus get status; List<Notice> get notices; NoticeFilter get filter; String? get expandedNoticeId; Set<String> get pendingSaveIds; bool get bulkSaveInProgress; bool get isRefreshing; Failure? get failure;
/// Create a copy of NoticeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeStateCopyWith<NoticeState> get copyWith => _$NoticeStateCopyWithImpl<NoticeState>(this as NoticeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoticeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.notices, _this.notices)&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&(identical(other.expandedNoticeId, _this.expandedNoticeId) || other.expandedNoticeId == _this.expandedNoticeId)&&const DeepCollectionEquality().equals(other.pendingSaveIds, _this.pendingSaveIds)&&(identical(other.bulkSaveInProgress, _this.bulkSaveInProgress) || other.bulkSaveInProgress == _this.bulkSaveInProgress)&&(identical(other.isRefreshing, _this.isRefreshing) || other.isRefreshing == _this.isRefreshing)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as NoticeState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.notices),_this.filter,_this.expandedNoticeId,const DeepCollectionEquality().hash(_this.pendingSaveIds),_this.bulkSaveInProgress,_this.isRefreshing,_this.failure);
}

@override
String toString() {
  final _this = this as NoticeState;
  return 'NoticeState(status: ${_this.status}, notices: ${_this.notices}, filter: ${_this.filter}, expandedNoticeId: ${_this.expandedNoticeId}, pendingSaveIds: ${_this.pendingSaveIds}, bulkSaveInProgress: ${_this.bulkSaveInProgress}, isRefreshing: ${_this.isRefreshing}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $NoticeStateCopyWith<$Res>  {
  factory $NoticeStateCopyWith(NoticeState value, $Res Function(NoticeState) _then) = _$NoticeStateCopyWithImpl;
@useResult
$Res call({
 NoticeStatus status, List<Notice> notices, NoticeFilter filter, String? expandedNoticeId, Set<String> pendingSaveIds, bool bulkSaveInProgress, bool isRefreshing, Failure? failure
});




}
/// @nodoc
class _$NoticeStateCopyWithImpl<$Res>
    implements $NoticeStateCopyWith<$Res> {
  _$NoticeStateCopyWithImpl(this._self, this._then);

  final NoticeState _self;
  final $Res Function(NoticeState) _then;

/// Create a copy of NoticeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? notices = null,Object? filter = null,Object? expandedNoticeId = freezed,Object? pendingSaveIds = null,Object? bulkSaveInProgress = null,Object? isRefreshing = null,Object? failure = freezed,}) {
  return _then(NoticeState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NoticeStatus,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedNoticeId: freezed == expandedNoticeId ? _self.expandedNoticeId : expandedNoticeId // ignore: cast_nullable_to_non_nullable
as String?,pendingSaveIds: null == pendingSaveIds ? _self.pendingSaveIds : pendingSaveIds // ignore: cast_nullable_to_non_nullable
as Set<String>,bulkSaveInProgress: null == bulkSaveInProgress ? _self.bulkSaveInProgress : bulkSaveInProgress // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeState].
extension NoticeStatePatterns on NoticeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeState value)  $default,){
final _that = this;
switch (_that) {
case _NoticeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeState value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoticeStatus status,  List<Notice> notices,  NoticeFilter filter,  String? expandedNoticeId,  Set<String> pendingSaveIds,  bool bulkSaveInProgress,  bool isRefreshing,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeState() when $default != null:
return $default(_that.status,_that.notices,_that.filter,_that.expandedNoticeId,_that.pendingSaveIds,_that.bulkSaveInProgress,_that.isRefreshing,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoticeStatus status,  List<Notice> notices,  NoticeFilter filter,  String? expandedNoticeId,  Set<String> pendingSaveIds,  bool bulkSaveInProgress,  bool isRefreshing,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _NoticeState():
return $default(_that.status,_that.notices,_that.filter,_that.expandedNoticeId,_that.pendingSaveIds,_that.bulkSaveInProgress,_that.isRefreshing,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoticeStatus status,  List<Notice> notices,  NoticeFilter filter,  String? expandedNoticeId,  Set<String> pendingSaveIds,  bool bulkSaveInProgress,  bool isRefreshing,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _NoticeState() when $default != null:
return $default(_that.status,_that.notices,_that.filter,_that.expandedNoticeId,_that.pendingSaveIds,_that.bulkSaveInProgress,_that.isRefreshing,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _NoticeState extends NoticeState {
  const _NoticeState({this.status = NoticeStatus.initial,  List<Notice> notices = const <Notice>[], this.filter = NoticeFilter.all, this.expandedNoticeId,  Set<String> pendingSaveIds = const <String>{}, this.bulkSaveInProgress = false, this.isRefreshing = false, this.failure}): _notices = notices,_pendingSaveIds = pendingSaveIds,super._();
  

@override@JsonKey() final  NoticeStatus status;
 final  List<Notice> _notices;
@override@JsonKey() List<Notice> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}

@override@JsonKey() final  NoticeFilter filter;
@override final  String? expandedNoticeId;
 final  Set<String> _pendingSaveIds;
@override@JsonKey() Set<String> get pendingSaveIds {
  if (_pendingSaveIds is EqualUnmodifiableSetView) return _pendingSaveIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingSaveIds);
}

@override@JsonKey() final  bool bulkSaveInProgress;
@override@JsonKey() final  bool isRefreshing;
@override final  Failure? failure;

/// Create a copy of NoticeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeStateCopyWith<_NoticeState> get copyWith => __$NoticeStateCopyWithImpl<_NoticeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.notices, _notices)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.expandedNoticeId, expandedNoticeId) || other.expandedNoticeId == expandedNoticeId)&&const DeepCollectionEquality().equals(other.pendingSaveIds, _pendingSaveIds)&&(identical(other.bulkSaveInProgress, bulkSaveInProgress) || other.bulkSaveInProgress == bulkSaveInProgress)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_notices),filter,expandedNoticeId,const DeepCollectionEquality().hash(_pendingSaveIds),bulkSaveInProgress,isRefreshing,failure);
}

@override
String toString() {
    return 'NoticeState(status: $status, notices: $notices, filter: $filter, expandedNoticeId: $expandedNoticeId, pendingSaveIds: $pendingSaveIds, bulkSaveInProgress: $bulkSaveInProgress, isRefreshing: $isRefreshing, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$NoticeStateCopyWith<$Res> implements $NoticeStateCopyWith<$Res> {
  factory _$NoticeStateCopyWith(_NoticeState value, $Res Function(_NoticeState) _then) = __$NoticeStateCopyWithImpl;
@override @useResult
$Res call({
 NoticeStatus status, List<Notice> notices, NoticeFilter filter, String? expandedNoticeId, Set<String> pendingSaveIds, bool bulkSaveInProgress, bool isRefreshing, Failure? failure
});




}
/// @nodoc
class __$NoticeStateCopyWithImpl<$Res>
    implements _$NoticeStateCopyWith<$Res> {
  __$NoticeStateCopyWithImpl(this._self, this._then);

  final _NoticeState _self;
  final $Res Function(_NoticeState) _then;

/// Create a copy of NoticeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? notices = null,Object? filter = null,Object? expandedNoticeId = freezed,Object? pendingSaveIds = null,Object? bulkSaveInProgress = null,Object? isRefreshing = null,Object? failure = freezed,}) {
  return _then(_NoticeState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NoticeStatus,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<Notice>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as NoticeFilter,expandedNoticeId: freezed == expandedNoticeId ? _self.expandedNoticeId : expandedNoticeId // ignore: cast_nullable_to_non_nullable
as String?,pendingSaveIds: null == pendingSaveIds ? _self._pendingSaveIds : pendingSaveIds // ignore: cast_nullable_to_non_nullable
as Set<String>,bulkSaveInProgress: null == bulkSaveInProgress ? _self.bulkSaveInProgress : bulkSaveInProgress // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
