// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'calendar_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EventAttendee {

 String? get name; String? get email; AttendeeResponseStatus get status;
/// Create a copy of EventAttendee
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventAttendeeCopyWith<EventAttendee> get copyWith => _$EventAttendeeCopyWithImpl<EventAttendee>(this as EventAttendee, _$identity);

  /// Serializes this EventAttendee to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EventAttendee;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventAttendee&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EventAttendee;
  return Object.hash(runtimeType,_this.name,_this.email,_this.status);
}

@override
String toString() {
  final _this = this as EventAttendee;
  return 'EventAttendee(name: ${_this.name}, email: ${_this.email}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $EventAttendeeCopyWith<$Res>  {
  factory $EventAttendeeCopyWith(EventAttendee value, $Res Function(EventAttendee) _then) = _$EventAttendeeCopyWithImpl;
@useResult
$Res call({
 String? name, String? email, AttendeeResponseStatus status
});




}
/// @nodoc
class _$EventAttendeeCopyWithImpl<$Res>
    implements $EventAttendeeCopyWith<$Res> {
  _$EventAttendeeCopyWithImpl(this._self, this._then);

  final EventAttendee _self;
  final $Res Function(EventAttendee) _then;

/// Create a copy of EventAttendee
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? email = freezed,Object? status = null,}) {
  return _then(EventAttendee(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttendeeResponseStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [EventAttendee].
extension EventAttendeePatterns on EventAttendee {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventAttendee value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventAttendee() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventAttendee value)  $default,){
final _that = this;
switch (_that) {
case _EventAttendee():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventAttendee value)?  $default,){
final _that = this;
switch (_that) {
case _EventAttendee() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  String? email,  AttendeeResponseStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventAttendee() when $default != null:
return $default(_that.name,_that.email,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  String? email,  AttendeeResponseStatus status)  $default,) {final _that = this;
switch (_that) {
case _EventAttendee():
return $default(_that.name,_that.email,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  String? email,  AttendeeResponseStatus status)?  $default,) {final _that = this;
switch (_that) {
case _EventAttendee() when $default != null:
return $default(_that.name,_that.email,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EventAttendee implements EventAttendee {
  const _EventAttendee({this.name, this.email, this.status = AttendeeResponseStatus.none});
  factory _EventAttendee.fromJson(Map<String, dynamic> json) => _$EventAttendeeFromJson(json);

@override final  String? name;
@override final  String? email;
@override@JsonKey() final  AttendeeResponseStatus status;

/// Create a copy of EventAttendee
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventAttendeeCopyWith<_EventAttendee> get copyWith => __$EventAttendeeCopyWithImpl<_EventAttendee>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventAttendeeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventAttendee&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,email,status);
}

@override
String toString() {
    return 'EventAttendee(name: $name, email: $email, status: $status)';
}


}

/// @nodoc
abstract mixin class _$EventAttendeeCopyWith<$Res> implements $EventAttendeeCopyWith<$Res> {
  factory _$EventAttendeeCopyWith(_EventAttendee value, $Res Function(_EventAttendee) _then) = __$EventAttendeeCopyWithImpl;
@override @useResult
$Res call({
 String? name, String? email, AttendeeResponseStatus status
});




}
/// @nodoc
class __$EventAttendeeCopyWithImpl<$Res>
    implements _$EventAttendeeCopyWith<$Res> {
  __$EventAttendeeCopyWithImpl(this._self, this._then);

  final _EventAttendee _self;
  final $Res Function(_EventAttendee) _then;

/// Create a copy of EventAttendee
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? email = freezed,Object? status = null,}) {
  return _then(_EventAttendee(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AttendeeResponseStatus,
  ));
}


}

/// @nodoc
mixin _$EventReminder {

 String get id; String get eventId; int get minutesBefore; int get notificationId;
/// Create a copy of EventReminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventReminderCopyWith<EventReminder> get copyWith => _$EventReminderCopyWithImpl<EventReminder>(this as EventReminder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventReminder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventReminder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.minutesBefore, _this.minutesBefore) || other.minutesBefore == _this.minutesBefore)&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId));
}


@override
int get hashCode {
  final _this = this as EventReminder;
  return Object.hash(runtimeType,_this.id,_this.eventId,_this.minutesBefore,_this.notificationId);
}

@override
String toString() {
  final _this = this as EventReminder;
  return 'EventReminder(id: ${_this.id}, eventId: ${_this.eventId}, minutesBefore: ${_this.minutesBefore}, notificationId: ${_this.notificationId})';
}


}

/// @nodoc
abstract mixin class $EventReminderCopyWith<$Res>  {
  factory $EventReminderCopyWith(EventReminder value, $Res Function(EventReminder) _then) = _$EventReminderCopyWithImpl;
@useResult
$Res call({
 String id, String eventId, int minutesBefore, int notificationId
});




}
/// @nodoc
class _$EventReminderCopyWithImpl<$Res>
    implements $EventReminderCopyWith<$Res> {
  _$EventReminderCopyWithImpl(this._self, this._then);

  final EventReminder _self;
  final $Res Function(EventReminder) _then;

/// Create a copy of EventReminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? eventId = null,Object? minutesBefore = null,Object? notificationId = null,}) {
  return _then(EventReminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,minutesBefore: null == minutesBefore ? _self.minutesBefore : minutesBefore // ignore: cast_nullable_to_non_nullable
as int,notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [EventReminder].
extension EventReminderPatterns on EventReminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventReminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventReminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventReminder value)  $default,){
final _that = this;
switch (_that) {
case _EventReminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventReminder value)?  $default,){
final _that = this;
switch (_that) {
case _EventReminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String eventId,  int minutesBefore,  int notificationId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventReminder() when $default != null:
return $default(_that.id,_that.eventId,_that.minutesBefore,_that.notificationId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String eventId,  int minutesBefore,  int notificationId)  $default,) {final _that = this;
switch (_that) {
case _EventReminder():
return $default(_that.id,_that.eventId,_that.minutesBefore,_that.notificationId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String eventId,  int minutesBefore,  int notificationId)?  $default,) {final _that = this;
switch (_that) {
case _EventReminder() when $default != null:
return $default(_that.id,_that.eventId,_that.minutesBefore,_that.notificationId);case _:
  return null;

}
}

}

/// @nodoc


class _EventReminder implements EventReminder {
  const _EventReminder({required this.id, required this.eventId, required this.minutesBefore, required this.notificationId});
  

@override final  String id;
@override final  String eventId;
@override final  int minutesBefore;
@override final  int notificationId;

/// Create a copy of EventReminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventReminderCopyWith<_EventReminder> get copyWith => __$EventReminderCopyWithImpl<_EventReminder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventReminder&&(identical(other.id, id) || other.id == id)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.minutesBefore, minutesBefore) || other.minutesBefore == minutesBefore)&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,eventId,minutesBefore,notificationId);
}

@override
String toString() {
    return 'EventReminder(id: $id, eventId: $eventId, minutesBefore: $minutesBefore, notificationId: $notificationId)';
}


}

/// @nodoc
abstract mixin class _$EventReminderCopyWith<$Res> implements $EventReminderCopyWith<$Res> {
  factory _$EventReminderCopyWith(_EventReminder value, $Res Function(_EventReminder) _then) = __$EventReminderCopyWithImpl;
@override @useResult
$Res call({
 String id, String eventId, int minutesBefore, int notificationId
});




}
/// @nodoc
class __$EventReminderCopyWithImpl<$Res>
    implements _$EventReminderCopyWith<$Res> {
  __$EventReminderCopyWithImpl(this._self, this._then);

  final _EventReminder _self;
  final $Res Function(_EventReminder) _then;

/// Create a copy of EventReminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? eventId = null,Object? minutesBefore = null,Object? notificationId = null,}) {
  return _then(_EventReminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,minutesBefore: null == minutesBefore ? _self.minutesBefore : minutesBefore // ignore: cast_nullable_to_non_nullable
as int,notificationId: null == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$CalendarAccount {

 String get id; String get name; int get colorHex; CalendarSourceType get sourceType; String? get nativeCalendarId; String? get accountName; bool get isVisible; bool get isDefault; bool get isReadOnly; DateTime get createdAt;
/// Create a copy of CalendarAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarAccountCopyWith<CalendarAccount> get copyWith => _$CalendarAccountCopyWithImpl<CalendarAccount>(this as CalendarAccount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CalendarAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarAccount&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.colorHex, _this.colorHex) || other.colorHex == _this.colorHex)&&(identical(other.sourceType, _this.sourceType) || other.sourceType == _this.sourceType)&&(identical(other.nativeCalendarId, _this.nativeCalendarId) || other.nativeCalendarId == _this.nativeCalendarId)&&(identical(other.accountName, _this.accountName) || other.accountName == _this.accountName)&&(identical(other.isVisible, _this.isVisible) || other.isVisible == _this.isVisible)&&(identical(other.isDefault, _this.isDefault) || other.isDefault == _this.isDefault)&&(identical(other.isReadOnly, _this.isReadOnly) || other.isReadOnly == _this.isReadOnly)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as CalendarAccount;
  return Object.hash(runtimeType,_this.id,_this.name,_this.colorHex,_this.sourceType,_this.nativeCalendarId,_this.accountName,_this.isVisible,_this.isDefault,_this.isReadOnly,_this.createdAt);
}

@override
String toString() {
  final _this = this as CalendarAccount;
  return 'CalendarAccount(id: ${_this.id}, name: ${_this.name}, colorHex: ${_this.colorHex}, sourceType: ${_this.sourceType}, nativeCalendarId: ${_this.nativeCalendarId}, accountName: ${_this.accountName}, isVisible: ${_this.isVisible}, isDefault: ${_this.isDefault}, isReadOnly: ${_this.isReadOnly}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CalendarAccountCopyWith<$Res>  {
  factory $CalendarAccountCopyWith(CalendarAccount value, $Res Function(CalendarAccount) _then) = _$CalendarAccountCopyWithImpl;
@useResult
$Res call({
 String id, String name, int colorHex, CalendarSourceType sourceType, String? nativeCalendarId, String? accountName, bool isVisible, bool isDefault, bool isReadOnly, DateTime createdAt
});




}
/// @nodoc
class _$CalendarAccountCopyWithImpl<$Res>
    implements $CalendarAccountCopyWith<$Res> {
  _$CalendarAccountCopyWithImpl(this._self, this._then);

  final CalendarAccount _self;
  final $Res Function(CalendarAccount) _then;

/// Create a copy of CalendarAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? colorHex = null,Object? sourceType = null,Object? nativeCalendarId = freezed,Object? accountName = freezed,Object? isVisible = null,Object? isDefault = null,Object? isReadOnly = null,Object? createdAt = null,}) {
  return _then(CalendarAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int,sourceType: null == sourceType ? _self.sourceType : sourceType // ignore: cast_nullable_to_non_nullable
as CalendarSourceType,nativeCalendarId: freezed == nativeCalendarId ? _self.nativeCalendarId : nativeCalendarId // ignore: cast_nullable_to_non_nullable
as String?,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,isVisible: null == isVisible ? _self.isVisible : isVisible // ignore: cast_nullable_to_non_nullable
as bool,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isReadOnly: null == isReadOnly ? _self.isReadOnly : isReadOnly // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CalendarAccount].
extension CalendarAccountPatterns on CalendarAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarAccount value)  $default,){
final _that = this;
switch (_that) {
case _CalendarAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarAccount value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int colorHex,  CalendarSourceType sourceType,  String? nativeCalendarId,  String? accountName,  bool isVisible,  bool isDefault,  bool isReadOnly,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarAccount() when $default != null:
return $default(_that.id,_that.name,_that.colorHex,_that.sourceType,_that.nativeCalendarId,_that.accountName,_that.isVisible,_that.isDefault,_that.isReadOnly,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int colorHex,  CalendarSourceType sourceType,  String? nativeCalendarId,  String? accountName,  bool isVisible,  bool isDefault,  bool isReadOnly,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _CalendarAccount():
return $default(_that.id,_that.name,_that.colorHex,_that.sourceType,_that.nativeCalendarId,_that.accountName,_that.isVisible,_that.isDefault,_that.isReadOnly,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int colorHex,  CalendarSourceType sourceType,  String? nativeCalendarId,  String? accountName,  bool isVisible,  bool isDefault,  bool isReadOnly,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CalendarAccount() when $default != null:
return $default(_that.id,_that.name,_that.colorHex,_that.sourceType,_that.nativeCalendarId,_that.accountName,_that.isVisible,_that.isDefault,_that.isReadOnly,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _CalendarAccount extends CalendarAccount {
  const _CalendarAccount({required this.id, required this.name, required this.colorHex, this.sourceType = CalendarSourceType.local, this.nativeCalendarId, this.accountName, this.isVisible = true, this.isDefault = false, this.isReadOnly = false, required this.createdAt}): super._();
  

@override final  String id;
@override final  String name;
@override final  int colorHex;
@override@JsonKey() final  CalendarSourceType sourceType;
@override final  String? nativeCalendarId;
@override final  String? accountName;
@override@JsonKey() final  bool isVisible;
@override@JsonKey() final  bool isDefault;
@override@JsonKey() final  bool isReadOnly;
@override final  DateTime createdAt;

/// Create a copy of CalendarAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarAccountCopyWith<_CalendarAccount> get copyWith => __$CalendarAccountCopyWithImpl<_CalendarAccount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarAccount&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&(identical(other.sourceType, sourceType) || other.sourceType == sourceType)&&(identical(other.nativeCalendarId, nativeCalendarId) || other.nativeCalendarId == nativeCalendarId)&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.isVisible, isVisible) || other.isVisible == isVisible)&&(identical(other.isDefault, isDefault) || other.isDefault == isDefault)&&(identical(other.isReadOnly, isReadOnly) || other.isReadOnly == isReadOnly)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,colorHex,sourceType,nativeCalendarId,accountName,isVisible,isDefault,isReadOnly,createdAt);
}

@override
String toString() {
    return 'CalendarAccount(id: $id, name: $name, colorHex: $colorHex, sourceType: $sourceType, nativeCalendarId: $nativeCalendarId, accountName: $accountName, isVisible: $isVisible, isDefault: $isDefault, isReadOnly: $isReadOnly, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CalendarAccountCopyWith<$Res> implements $CalendarAccountCopyWith<$Res> {
  factory _$CalendarAccountCopyWith(_CalendarAccount value, $Res Function(_CalendarAccount) _then) = __$CalendarAccountCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int colorHex, CalendarSourceType sourceType, String? nativeCalendarId, String? accountName, bool isVisible, bool isDefault, bool isReadOnly, DateTime createdAt
});




}
/// @nodoc
class __$CalendarAccountCopyWithImpl<$Res>
    implements _$CalendarAccountCopyWith<$Res> {
  __$CalendarAccountCopyWithImpl(this._self, this._then);

  final _CalendarAccount _self;
  final $Res Function(_CalendarAccount) _then;

/// Create a copy of CalendarAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? colorHex = null,Object? sourceType = null,Object? nativeCalendarId = freezed,Object? accountName = freezed,Object? isVisible = null,Object? isDefault = null,Object? isReadOnly = null,Object? createdAt = null,}) {
  return _then(_CalendarAccount(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int,sourceType: null == sourceType ? _self.sourceType : sourceType // ignore: cast_nullable_to_non_nullable
as CalendarSourceType,nativeCalendarId: freezed == nativeCalendarId ? _self.nativeCalendarId : nativeCalendarId // ignore: cast_nullable_to_non_nullable
as String?,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,isVisible: null == isVisible ? _self.isVisible : isVisible // ignore: cast_nullable_to_non_nullable
as bool,isDefault: null == isDefault ? _self.isDefault : isDefault // ignore: cast_nullable_to_non_nullable
as bool,isReadOnly: null == isReadOnly ? _self.isReadOnly : isReadOnly // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$EventExtension {

 String get nativeKey; CalendarEventType get eventType; String? get emoji; EventPriority get priority; String? get imagePath; DateTime get updatedAt;
/// Create a copy of EventExtension
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventExtensionCopyWith<EventExtension> get copyWith => _$EventExtensionCopyWithImpl<EventExtension>(this as EventExtension, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EventExtension;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EventExtension&&(identical(other.nativeKey, _this.nativeKey) || other.nativeKey == _this.nativeKey)&&(identical(other.eventType, _this.eventType) || other.eventType == _this.eventType)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.imagePath, _this.imagePath) || other.imagePath == _this.imagePath)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as EventExtension;
  return Object.hash(runtimeType,_this.nativeKey,_this.eventType,_this.emoji,_this.priority,_this.imagePath,_this.updatedAt);
}

@override
String toString() {
  final _this = this as EventExtension;
  return 'EventExtension(nativeKey: ${_this.nativeKey}, eventType: ${_this.eventType}, emoji: ${_this.emoji}, priority: ${_this.priority}, imagePath: ${_this.imagePath}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $EventExtensionCopyWith<$Res>  {
  factory $EventExtensionCopyWith(EventExtension value, $Res Function(EventExtension) _then) = _$EventExtensionCopyWithImpl;
@useResult
$Res call({
 String nativeKey, CalendarEventType eventType, String? emoji, EventPriority priority, String? imagePath, DateTime updatedAt
});




}
/// @nodoc
class _$EventExtensionCopyWithImpl<$Res>
    implements $EventExtensionCopyWith<$Res> {
  _$EventExtensionCopyWithImpl(this._self, this._then);

  final EventExtension _self;
  final $Res Function(EventExtension) _then;

/// Create a copy of EventExtension
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nativeKey = null,Object? eventType = null,Object? emoji = freezed,Object? priority = null,Object? imagePath = freezed,Object? updatedAt = null,}) {
  return _then(EventExtension(
nativeKey: null == nativeKey ? _self.nativeKey : nativeKey // ignore: cast_nullable_to_non_nullable
as String,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as CalendarEventType,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as EventPriority,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [EventExtension].
extension EventExtensionPatterns on EventExtension {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EventExtension value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EventExtension() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EventExtension value)  $default,){
final _that = this;
switch (_that) {
case _EventExtension():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EventExtension value)?  $default,){
final _that = this;
switch (_that) {
case _EventExtension() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nativeKey,  CalendarEventType eventType,  String? emoji,  EventPriority priority,  String? imagePath,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EventExtension() when $default != null:
return $default(_that.nativeKey,_that.eventType,_that.emoji,_that.priority,_that.imagePath,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nativeKey,  CalendarEventType eventType,  String? emoji,  EventPriority priority,  String? imagePath,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _EventExtension():
return $default(_that.nativeKey,_that.eventType,_that.emoji,_that.priority,_that.imagePath,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nativeKey,  CalendarEventType eventType,  String? emoji,  EventPriority priority,  String? imagePath,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _EventExtension() when $default != null:
return $default(_that.nativeKey,_that.eventType,_that.emoji,_that.priority,_that.imagePath,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _EventExtension extends EventExtension {
  const _EventExtension({required this.nativeKey, this.eventType = CalendarEventType.defaultEvent, this.emoji, this.priority = EventPriority.medium, this.imagePath, required this.updatedAt}): super._();
  

@override final  String nativeKey;
@override@JsonKey() final  CalendarEventType eventType;
@override final  String? emoji;
@override@JsonKey() final  EventPriority priority;
@override final  String? imagePath;
@override final  DateTime updatedAt;

/// Create a copy of EventExtension
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventExtensionCopyWith<_EventExtension> get copyWith => __$EventExtensionCopyWithImpl<_EventExtension>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EventExtension&&(identical(other.nativeKey, nativeKey) || other.nativeKey == nativeKey)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,nativeKey,eventType,emoji,priority,imagePath,updatedAt);
}

@override
String toString() {
    return 'EventExtension(nativeKey: $nativeKey, eventType: $eventType, emoji: $emoji, priority: $priority, imagePath: $imagePath, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$EventExtensionCopyWith<$Res> implements $EventExtensionCopyWith<$Res> {
  factory _$EventExtensionCopyWith(_EventExtension value, $Res Function(_EventExtension) _then) = __$EventExtensionCopyWithImpl;
@override @useResult
$Res call({
 String nativeKey, CalendarEventType eventType, String? emoji, EventPriority priority, String? imagePath, DateTime updatedAt
});




}
/// @nodoc
class __$EventExtensionCopyWithImpl<$Res>
    implements _$EventExtensionCopyWith<$Res> {
  __$EventExtensionCopyWithImpl(this._self, this._then);

  final _EventExtension _self;
  final $Res Function(_EventExtension) _then;

/// Create a copy of EventExtension
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nativeKey = null,Object? eventType = null,Object? emoji = freezed,Object? priority = null,Object? imagePath = freezed,Object? updatedAt = null,}) {
  return _then(_EventExtension(
nativeKey: null == nativeKey ? _self.nativeKey : nativeKey // ignore: cast_nullable_to_non_nullable
as String,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as CalendarEventType,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as EventPriority,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$CalendarEvent {

 String get id; String get calendarId; String? get nativeEventId; CalendarEventType get eventType; String get title; String? get emoji; String? get description; String? get location; bool get isAllDay; DateTime get startAt; DateTime get endAt; String get timezoneId; String? get rrule; List<String> get exdates; EventPriority get priority; String? get imagePath; List<EventAttendee> get attendees; List<EventReminder> get reminders; bool get isIgnored; bool get isDeleted; DateTime get updatedAt;
/// Create a copy of CalendarEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CalendarEventCopyWith<CalendarEvent> get copyWith => _$CalendarEventCopyWithImpl<CalendarEvent>(this as CalendarEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CalendarEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CalendarEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.calendarId, _this.calendarId) || other.calendarId == _this.calendarId)&&(identical(other.nativeEventId, _this.nativeEventId) || other.nativeEventId == _this.nativeEventId)&&(identical(other.eventType, _this.eventType) || other.eventType == _this.eventType)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.isAllDay, _this.isAllDay) || other.isAllDay == _this.isAllDay)&&(identical(other.startAt, _this.startAt) || other.startAt == _this.startAt)&&(identical(other.endAt, _this.endAt) || other.endAt == _this.endAt)&&(identical(other.timezoneId, _this.timezoneId) || other.timezoneId == _this.timezoneId)&&(identical(other.rrule, _this.rrule) || other.rrule == _this.rrule)&&const DeepCollectionEquality().equals(other.exdates, _this.exdates)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.imagePath, _this.imagePath) || other.imagePath == _this.imagePath)&&const DeepCollectionEquality().equals(other.attendees, _this.attendees)&&const DeepCollectionEquality().equals(other.reminders, _this.reminders)&&(identical(other.isIgnored, _this.isIgnored) || other.isIgnored == _this.isIgnored)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as CalendarEvent;
  return Object.hashAll([runtimeType,_this.id,_this.calendarId,_this.nativeEventId,_this.eventType,_this.title,_this.emoji,_this.description,_this.location,_this.isAllDay,_this.startAt,_this.endAt,_this.timezoneId,_this.rrule,const DeepCollectionEquality().hash(_this.exdates),_this.priority,_this.imagePath,const DeepCollectionEquality().hash(_this.attendees),const DeepCollectionEquality().hash(_this.reminders),_this.isIgnored,_this.isDeleted,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as CalendarEvent;
  return 'CalendarEvent(id: ${_this.id}, calendarId: ${_this.calendarId}, nativeEventId: ${_this.nativeEventId}, eventType: ${_this.eventType}, title: ${_this.title}, emoji: ${_this.emoji}, description: ${_this.description}, location: ${_this.location}, isAllDay: ${_this.isAllDay}, startAt: ${_this.startAt}, endAt: ${_this.endAt}, timezoneId: ${_this.timezoneId}, rrule: ${_this.rrule}, exdates: ${_this.exdates}, priority: ${_this.priority}, imagePath: ${_this.imagePath}, attendees: ${_this.attendees}, reminders: ${_this.reminders}, isIgnored: ${_this.isIgnored}, isDeleted: ${_this.isDeleted}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $CalendarEventCopyWith<$Res>  {
  factory $CalendarEventCopyWith(CalendarEvent value, $Res Function(CalendarEvent) _then) = _$CalendarEventCopyWithImpl;
@useResult
$Res call({
 String id, String calendarId, String? nativeEventId, CalendarEventType eventType, String title, String? emoji, String? description, String? location, bool isAllDay, DateTime startAt, DateTime endAt, String timezoneId, String? rrule, List<String> exdates, EventPriority priority, String? imagePath, List<EventAttendee> attendees, List<EventReminder> reminders, bool isIgnored, bool isDeleted, DateTime updatedAt
});




}
/// @nodoc
class _$CalendarEventCopyWithImpl<$Res>
    implements $CalendarEventCopyWith<$Res> {
  _$CalendarEventCopyWithImpl(this._self, this._then);

  final CalendarEvent _self;
  final $Res Function(CalendarEvent) _then;

/// Create a copy of CalendarEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? calendarId = null,Object? nativeEventId = freezed,Object? eventType = null,Object? title = null,Object? emoji = freezed,Object? description = freezed,Object? location = freezed,Object? isAllDay = null,Object? startAt = null,Object? endAt = null,Object? timezoneId = null,Object? rrule = freezed,Object? exdates = null,Object? priority = null,Object? imagePath = freezed,Object? attendees = null,Object? reminders = null,Object? isIgnored = null,Object? isDeleted = null,Object? updatedAt = null,}) {
  return _then(CalendarEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,calendarId: null == calendarId ? _self.calendarId : calendarId // ignore: cast_nullable_to_non_nullable
as String,nativeEventId: freezed == nativeEventId ? _self.nativeEventId : nativeEventId // ignore: cast_nullable_to_non_nullable
as String?,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as CalendarEventType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,isAllDay: null == isAllDay ? _self.isAllDay : isAllDay // ignore: cast_nullable_to_non_nullable
as bool,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime,timezoneId: null == timezoneId ? _self.timezoneId : timezoneId // ignore: cast_nullable_to_non_nullable
as String,rrule: freezed == rrule ? _self.rrule : rrule // ignore: cast_nullable_to_non_nullable
as String?,exdates: null == exdates ? _self.exdates : exdates // ignore: cast_nullable_to_non_nullable
as List<String>,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as EventPriority,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,attendees: null == attendees ? _self.attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<EventAttendee>,reminders: null == reminders ? _self.reminders : reminders // ignore: cast_nullable_to_non_nullable
as List<EventReminder>,isIgnored: null == isIgnored ? _self.isIgnored : isIgnored // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CalendarEvent].
extension CalendarEventPatterns on CalendarEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CalendarEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CalendarEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CalendarEvent value)  $default,){
final _that = this;
switch (_that) {
case _CalendarEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CalendarEvent value)?  $default,){
final _that = this;
switch (_that) {
case _CalendarEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String calendarId,  String? nativeEventId,  CalendarEventType eventType,  String title,  String? emoji,  String? description,  String? location,  bool isAllDay,  DateTime startAt,  DateTime endAt,  String timezoneId,  String? rrule,  List<String> exdates,  EventPriority priority,  String? imagePath,  List<EventAttendee> attendees,  List<EventReminder> reminders,  bool isIgnored,  bool isDeleted,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CalendarEvent() when $default != null:
return $default(_that.id,_that.calendarId,_that.nativeEventId,_that.eventType,_that.title,_that.emoji,_that.description,_that.location,_that.isAllDay,_that.startAt,_that.endAt,_that.timezoneId,_that.rrule,_that.exdates,_that.priority,_that.imagePath,_that.attendees,_that.reminders,_that.isIgnored,_that.isDeleted,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String calendarId,  String? nativeEventId,  CalendarEventType eventType,  String title,  String? emoji,  String? description,  String? location,  bool isAllDay,  DateTime startAt,  DateTime endAt,  String timezoneId,  String? rrule,  List<String> exdates,  EventPriority priority,  String? imagePath,  List<EventAttendee> attendees,  List<EventReminder> reminders,  bool isIgnored,  bool isDeleted,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _CalendarEvent():
return $default(_that.id,_that.calendarId,_that.nativeEventId,_that.eventType,_that.title,_that.emoji,_that.description,_that.location,_that.isAllDay,_that.startAt,_that.endAt,_that.timezoneId,_that.rrule,_that.exdates,_that.priority,_that.imagePath,_that.attendees,_that.reminders,_that.isIgnored,_that.isDeleted,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String calendarId,  String? nativeEventId,  CalendarEventType eventType,  String title,  String? emoji,  String? description,  String? location,  bool isAllDay,  DateTime startAt,  DateTime endAt,  String timezoneId,  String? rrule,  List<String> exdates,  EventPriority priority,  String? imagePath,  List<EventAttendee> attendees,  List<EventReminder> reminders,  bool isIgnored,  bool isDeleted,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _CalendarEvent() when $default != null:
return $default(_that.id,_that.calendarId,_that.nativeEventId,_that.eventType,_that.title,_that.emoji,_that.description,_that.location,_that.isAllDay,_that.startAt,_that.endAt,_that.timezoneId,_that.rrule,_that.exdates,_that.priority,_that.imagePath,_that.attendees,_that.reminders,_that.isIgnored,_that.isDeleted,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _CalendarEvent extends CalendarEvent {
  const _CalendarEvent({required this.id, required this.calendarId, this.nativeEventId, this.eventType = CalendarEventType.defaultEvent, required this.title, this.emoji, this.description, this.location, this.isAllDay = false, required this.startAt, required this.endAt, this.timezoneId = 'UTC', this.rrule,  List<String> exdates = const <String>[], this.priority = EventPriority.medium, this.imagePath,  List<EventAttendee> attendees = const <EventAttendee>[],  List<EventReminder> reminders = const <EventReminder>[], this.isIgnored = false, this.isDeleted = false, required this.updatedAt}): _exdates = exdates,_attendees = attendees,_reminders = reminders,super._();
  

@override final  String id;
@override final  String calendarId;
@override final  String? nativeEventId;
@override@JsonKey() final  CalendarEventType eventType;
@override final  String title;
@override final  String? emoji;
@override final  String? description;
@override final  String? location;
@override@JsonKey() final  bool isAllDay;
@override final  DateTime startAt;
@override final  DateTime endAt;
@override@JsonKey() final  String timezoneId;
@override final  String? rrule;
 final  List<String> _exdates;
@override@JsonKey() List<String> get exdates {
  if (_exdates is EqualUnmodifiableListView) return _exdates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exdates);
}

@override@JsonKey() final  EventPriority priority;
@override final  String? imagePath;
 final  List<EventAttendee> _attendees;
@override@JsonKey() List<EventAttendee> get attendees {
  if (_attendees is EqualUnmodifiableListView) return _attendees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attendees);
}

 final  List<EventReminder> _reminders;
@override@JsonKey() List<EventReminder> get reminders {
  if (_reminders is EqualUnmodifiableListView) return _reminders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reminders);
}

@override@JsonKey() final  bool isIgnored;
@override@JsonKey() final  bool isDeleted;
@override final  DateTime updatedAt;

/// Create a copy of CalendarEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CalendarEventCopyWith<_CalendarEvent> get copyWith => __$CalendarEventCopyWithImpl<_CalendarEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CalendarEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.calendarId, calendarId) || other.calendarId == calendarId)&&(identical(other.nativeEventId, nativeEventId) || other.nativeEventId == nativeEventId)&&(identical(other.eventType, eventType) || other.eventType == eventType)&&(identical(other.title, title) || other.title == title)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.description, description) || other.description == description)&&(identical(other.location, location) || other.location == location)&&(identical(other.isAllDay, isAllDay) || other.isAllDay == isAllDay)&&(identical(other.startAt, startAt) || other.startAt == startAt)&&(identical(other.endAt, endAt) || other.endAt == endAt)&&(identical(other.timezoneId, timezoneId) || other.timezoneId == timezoneId)&&(identical(other.rrule, rrule) || other.rrule == rrule)&&const DeepCollectionEquality().equals(other.exdates, _exdates)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&const DeepCollectionEquality().equals(other.attendees, _attendees)&&const DeepCollectionEquality().equals(other.reminders, _reminders)&&(identical(other.isIgnored, isIgnored) || other.isIgnored == isIgnored)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,calendarId,nativeEventId,eventType,title,emoji,description,location,isAllDay,startAt,endAt,timezoneId,rrule,const DeepCollectionEquality().hash(_exdates),priority,imagePath,const DeepCollectionEquality().hash(_attendees),const DeepCollectionEquality().hash(_reminders),isIgnored,isDeleted,updatedAt]);
}

@override
String toString() {
    return 'CalendarEvent(id: $id, calendarId: $calendarId, nativeEventId: $nativeEventId, eventType: $eventType, title: $title, emoji: $emoji, description: $description, location: $location, isAllDay: $isAllDay, startAt: $startAt, endAt: $endAt, timezoneId: $timezoneId, rrule: $rrule, exdates: $exdates, priority: $priority, imagePath: $imagePath, attendees: $attendees, reminders: $reminders, isIgnored: $isIgnored, isDeleted: $isDeleted, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$CalendarEventCopyWith<$Res> implements $CalendarEventCopyWith<$Res> {
  factory _$CalendarEventCopyWith(_CalendarEvent value, $Res Function(_CalendarEvent) _then) = __$CalendarEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String calendarId, String? nativeEventId, CalendarEventType eventType, String title, String? emoji, String? description, String? location, bool isAllDay, DateTime startAt, DateTime endAt, String timezoneId, String? rrule, List<String> exdates, EventPriority priority, String? imagePath, List<EventAttendee> attendees, List<EventReminder> reminders, bool isIgnored, bool isDeleted, DateTime updatedAt
});




}
/// @nodoc
class __$CalendarEventCopyWithImpl<$Res>
    implements _$CalendarEventCopyWith<$Res> {
  __$CalendarEventCopyWithImpl(this._self, this._then);

  final _CalendarEvent _self;
  final $Res Function(_CalendarEvent) _then;

/// Create a copy of CalendarEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? calendarId = null,Object? nativeEventId = freezed,Object? eventType = null,Object? title = null,Object? emoji = freezed,Object? description = freezed,Object? location = freezed,Object? isAllDay = null,Object? startAt = null,Object? endAt = null,Object? timezoneId = null,Object? rrule = freezed,Object? exdates = null,Object? priority = null,Object? imagePath = freezed,Object? attendees = null,Object? reminders = null,Object? isIgnored = null,Object? isDeleted = null,Object? updatedAt = null,}) {
  return _then(_CalendarEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,calendarId: null == calendarId ? _self.calendarId : calendarId // ignore: cast_nullable_to_non_nullable
as String,nativeEventId: freezed == nativeEventId ? _self.nativeEventId : nativeEventId // ignore: cast_nullable_to_non_nullable
as String?,eventType: null == eventType ? _self.eventType : eventType // ignore: cast_nullable_to_non_nullable
as CalendarEventType,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String?,isAllDay: null == isAllDay ? _self.isAllDay : isAllDay // ignore: cast_nullable_to_non_nullable
as bool,startAt: null == startAt ? _self.startAt : startAt // ignore: cast_nullable_to_non_nullable
as DateTime,endAt: null == endAt ? _self.endAt : endAt // ignore: cast_nullable_to_non_nullable
as DateTime,timezoneId: null == timezoneId ? _self.timezoneId : timezoneId // ignore: cast_nullable_to_non_nullable
as String,rrule: freezed == rrule ? _self.rrule : rrule // ignore: cast_nullable_to_non_nullable
as String?,exdates: null == exdates ? _self._exdates : exdates // ignore: cast_nullable_to_non_nullable
as List<String>,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as EventPriority,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,attendees: null == attendees ? _self._attendees : attendees // ignore: cast_nullable_to_non_nullable
as List<EventAttendee>,reminders: null == reminders ? _self._reminders : reminders // ignore: cast_nullable_to_non_nullable
as List<EventReminder>,isIgnored: null == isIgnored ? _self.isIgnored : isIgnored // ignore: cast_nullable_to_non_nullable
as bool,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
