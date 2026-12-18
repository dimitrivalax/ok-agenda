// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppSettings {

 AppThemeMode get themeMode; AppLocaleCode get localeCode; int get firstDayOfWeek; List<int> get weekendDays; bool get showWeekNumbers; bool get showImportantDatesInMonth; bool get lockTimezone; String? get lockedTimezoneId; int get defaultReminderMinutes; int get allDayReminderMinutes; bool get notificationsEnabled; bool get contactsSyncEnabled; String get holidayCountryCode; bool get holidaysEnabled; bool get showIgnoredEvents; bool get showTasksInCalendar; bool get showNotesInCalendar; bool get weatherUseGps; String? get weatherManualCity; double? get weatherManualLat; double? get weatherManualLon; WeatherUnit get weatherUnit;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.localeCode, _this.localeCode) || other.localeCode == _this.localeCode)&&(identical(other.firstDayOfWeek, _this.firstDayOfWeek) || other.firstDayOfWeek == _this.firstDayOfWeek)&&const DeepCollectionEquality().equals(other.weekendDays, _this.weekendDays)&&(identical(other.showWeekNumbers, _this.showWeekNumbers) || other.showWeekNumbers == _this.showWeekNumbers)&&(identical(other.showImportantDatesInMonth, _this.showImportantDatesInMonth) || other.showImportantDatesInMonth == _this.showImportantDatesInMonth)&&(identical(other.lockTimezone, _this.lockTimezone) || other.lockTimezone == _this.lockTimezone)&&(identical(other.lockedTimezoneId, _this.lockedTimezoneId) || other.lockedTimezoneId == _this.lockedTimezoneId)&&(identical(other.defaultReminderMinutes, _this.defaultReminderMinutes) || other.defaultReminderMinutes == _this.defaultReminderMinutes)&&(identical(other.allDayReminderMinutes, _this.allDayReminderMinutes) || other.allDayReminderMinutes == _this.allDayReminderMinutes)&&(identical(other.notificationsEnabled, _this.notificationsEnabled) || other.notificationsEnabled == _this.notificationsEnabled)&&(identical(other.contactsSyncEnabled, _this.contactsSyncEnabled) || other.contactsSyncEnabled == _this.contactsSyncEnabled)&&(identical(other.holidayCountryCode, _this.holidayCountryCode) || other.holidayCountryCode == _this.holidayCountryCode)&&(identical(other.holidaysEnabled, _this.holidaysEnabled) || other.holidaysEnabled == _this.holidaysEnabled)&&(identical(other.showIgnoredEvents, _this.showIgnoredEvents) || other.showIgnoredEvents == _this.showIgnoredEvents)&&(identical(other.showTasksInCalendar, _this.showTasksInCalendar) || other.showTasksInCalendar == _this.showTasksInCalendar)&&(identical(other.showNotesInCalendar, _this.showNotesInCalendar) || other.showNotesInCalendar == _this.showNotesInCalendar)&&(identical(other.weatherUseGps, _this.weatherUseGps) || other.weatherUseGps == _this.weatherUseGps)&&(identical(other.weatherManualCity, _this.weatherManualCity) || other.weatherManualCity == _this.weatherManualCity)&&(identical(other.weatherManualLat, _this.weatherManualLat) || other.weatherManualLat == _this.weatherManualLat)&&(identical(other.weatherManualLon, _this.weatherManualLon) || other.weatherManualLon == _this.weatherManualLon)&&(identical(other.weatherUnit, _this.weatherUnit) || other.weatherUnit == _this.weatherUnit));
}


@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hashAll([runtimeType,_this.themeMode,_this.localeCode,_this.firstDayOfWeek,const DeepCollectionEquality().hash(_this.weekendDays),_this.showWeekNumbers,_this.showImportantDatesInMonth,_this.lockTimezone,_this.lockedTimezoneId,_this.defaultReminderMinutes,_this.allDayReminderMinutes,_this.notificationsEnabled,_this.contactsSyncEnabled,_this.holidayCountryCode,_this.holidaysEnabled,_this.showIgnoredEvents,_this.showTasksInCalendar,_this.showNotesInCalendar,_this.weatherUseGps,_this.weatherManualCity,_this.weatherManualLat,_this.weatherManualLon,_this.weatherUnit]);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(themeMode: ${_this.themeMode}, localeCode: ${_this.localeCode}, firstDayOfWeek: ${_this.firstDayOfWeek}, weekendDays: ${_this.weekendDays}, showWeekNumbers: ${_this.showWeekNumbers}, showImportantDatesInMonth: ${_this.showImportantDatesInMonth}, lockTimezone: ${_this.lockTimezone}, lockedTimezoneId: ${_this.lockedTimezoneId}, defaultReminderMinutes: ${_this.defaultReminderMinutes}, allDayReminderMinutes: ${_this.allDayReminderMinutes}, notificationsEnabled: ${_this.notificationsEnabled}, contactsSyncEnabled: ${_this.contactsSyncEnabled}, holidayCountryCode: ${_this.holidayCountryCode}, holidaysEnabled: ${_this.holidaysEnabled}, showIgnoredEvents: ${_this.showIgnoredEvents}, showTasksInCalendar: ${_this.showTasksInCalendar}, showNotesInCalendar: ${_this.showNotesInCalendar}, weatherUseGps: ${_this.weatherUseGps}, weatherManualCity: ${_this.weatherManualCity}, weatherManualLat: ${_this.weatherManualLat}, weatherManualLon: ${_this.weatherManualLon}, weatherUnit: ${_this.weatherUnit})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 AppThemeMode themeMode, AppLocaleCode localeCode, int firstDayOfWeek, List<int> weekendDays, bool showWeekNumbers, bool showImportantDatesInMonth, bool lockTimezone, String? lockedTimezoneId, int defaultReminderMinutes, int allDayReminderMinutes, bool notificationsEnabled, bool contactsSyncEnabled, String holidayCountryCode, bool holidaysEnabled, bool showIgnoredEvents, bool showTasksInCalendar, bool showNotesInCalendar, bool weatherUseGps, String? weatherManualCity, double? weatherManualLat, double? weatherManualLon, WeatherUnit weatherUnit
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? localeCode = null,Object? firstDayOfWeek = null,Object? weekendDays = null,Object? showWeekNumbers = null,Object? showImportantDatesInMonth = null,Object? lockTimezone = null,Object? lockedTimezoneId = freezed,Object? defaultReminderMinutes = null,Object? allDayReminderMinutes = null,Object? notificationsEnabled = null,Object? contactsSyncEnabled = null,Object? holidayCountryCode = null,Object? holidaysEnabled = null,Object? showIgnoredEvents = null,Object? showTasksInCalendar = null,Object? showNotesInCalendar = null,Object? weatherUseGps = null,Object? weatherManualCity = freezed,Object? weatherManualLat = freezed,Object? weatherManualLon = freezed,Object? weatherUnit = null,}) {
  return _then(AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,localeCode: null == localeCode ? _self.localeCode : localeCode // ignore: cast_nullable_to_non_nullable
as AppLocaleCode,firstDayOfWeek: null == firstDayOfWeek ? _self.firstDayOfWeek : firstDayOfWeek // ignore: cast_nullable_to_non_nullable
as int,weekendDays: null == weekendDays ? _self.weekendDays : weekendDays // ignore: cast_nullable_to_non_nullable
as List<int>,showWeekNumbers: null == showWeekNumbers ? _self.showWeekNumbers : showWeekNumbers // ignore: cast_nullable_to_non_nullable
as bool,showImportantDatesInMonth: null == showImportantDatesInMonth ? _self.showImportantDatesInMonth : showImportantDatesInMonth // ignore: cast_nullable_to_non_nullable
as bool,lockTimezone: null == lockTimezone ? _self.lockTimezone : lockTimezone // ignore: cast_nullable_to_non_nullable
as bool,lockedTimezoneId: freezed == lockedTimezoneId ? _self.lockedTimezoneId : lockedTimezoneId // ignore: cast_nullable_to_non_nullable
as String?,defaultReminderMinutes: null == defaultReminderMinutes ? _self.defaultReminderMinutes : defaultReminderMinutes // ignore: cast_nullable_to_non_nullable
as int,allDayReminderMinutes: null == allDayReminderMinutes ? _self.allDayReminderMinutes : allDayReminderMinutes // ignore: cast_nullable_to_non_nullable
as int,notificationsEnabled: null == notificationsEnabled ? _self.notificationsEnabled : notificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,contactsSyncEnabled: null == contactsSyncEnabled ? _self.contactsSyncEnabled : contactsSyncEnabled // ignore: cast_nullable_to_non_nullable
as bool,holidayCountryCode: null == holidayCountryCode ? _self.holidayCountryCode : holidayCountryCode // ignore: cast_nullable_to_non_nullable
as String,holidaysEnabled: null == holidaysEnabled ? _self.holidaysEnabled : holidaysEnabled // ignore: cast_nullable_to_non_nullable
as bool,showIgnoredEvents: null == showIgnoredEvents ? _self.showIgnoredEvents : showIgnoredEvents // ignore: cast_nullable_to_non_nullable
as bool,showTasksInCalendar: null == showTasksInCalendar ? _self.showTasksInCalendar : showTasksInCalendar // ignore: cast_nullable_to_non_nullable
as bool,showNotesInCalendar: null == showNotesInCalendar ? _self.showNotesInCalendar : showNotesInCalendar // ignore: cast_nullable_to_non_nullable
as bool,weatherUseGps: null == weatherUseGps ? _self.weatherUseGps : weatherUseGps // ignore: cast_nullable_to_non_nullable
as bool,weatherManualCity: freezed == weatherManualCity ? _self.weatherManualCity : weatherManualCity // ignore: cast_nullable_to_non_nullable
as String?,weatherManualLat: freezed == weatherManualLat ? _self.weatherManualLat : weatherManualLat // ignore: cast_nullable_to_non_nullable
as double?,weatherManualLon: freezed == weatherManualLon ? _self.weatherManualLon : weatherManualLon // ignore: cast_nullable_to_non_nullable
as double?,weatherUnit: null == weatherUnit ? _self.weatherUnit : weatherUnit // ignore: cast_nullable_to_non_nullable
as WeatherUnit,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppThemeMode themeMode,  AppLocaleCode localeCode,  int firstDayOfWeek,  List<int> weekendDays,  bool showWeekNumbers,  bool showImportantDatesInMonth,  bool lockTimezone,  String? lockedTimezoneId,  int defaultReminderMinutes,  int allDayReminderMinutes,  bool notificationsEnabled,  bool contactsSyncEnabled,  String holidayCountryCode,  bool holidaysEnabled,  bool showIgnoredEvents,  bool showTasksInCalendar,  bool showNotesInCalendar,  bool weatherUseGps,  String? weatherManualCity,  double? weatherManualLat,  double? weatherManualLon,  WeatherUnit weatherUnit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.localeCode,_that.firstDayOfWeek,_that.weekendDays,_that.showWeekNumbers,_that.showImportantDatesInMonth,_that.lockTimezone,_that.lockedTimezoneId,_that.defaultReminderMinutes,_that.allDayReminderMinutes,_that.notificationsEnabled,_that.contactsSyncEnabled,_that.holidayCountryCode,_that.holidaysEnabled,_that.showIgnoredEvents,_that.showTasksInCalendar,_that.showNotesInCalendar,_that.weatherUseGps,_that.weatherManualCity,_that.weatherManualLat,_that.weatherManualLon,_that.weatherUnit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppThemeMode themeMode,  AppLocaleCode localeCode,  int firstDayOfWeek,  List<int> weekendDays,  bool showWeekNumbers,  bool showImportantDatesInMonth,  bool lockTimezone,  String? lockedTimezoneId,  int defaultReminderMinutes,  int allDayReminderMinutes,  bool notificationsEnabled,  bool contactsSyncEnabled,  String holidayCountryCode,  bool holidaysEnabled,  bool showIgnoredEvents,  bool showTasksInCalendar,  bool showNotesInCalendar,  bool weatherUseGps,  String? weatherManualCity,  double? weatherManualLat,  double? weatherManualLon,  WeatherUnit weatherUnit)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.themeMode,_that.localeCode,_that.firstDayOfWeek,_that.weekendDays,_that.showWeekNumbers,_that.showImportantDatesInMonth,_that.lockTimezone,_that.lockedTimezoneId,_that.defaultReminderMinutes,_that.allDayReminderMinutes,_that.notificationsEnabled,_that.contactsSyncEnabled,_that.holidayCountryCode,_that.holidaysEnabled,_that.showIgnoredEvents,_that.showTasksInCalendar,_that.showNotesInCalendar,_that.weatherUseGps,_that.weatherManualCity,_that.weatherManualLat,_that.weatherManualLon,_that.weatherUnit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppThemeMode themeMode,  AppLocaleCode localeCode,  int firstDayOfWeek,  List<int> weekendDays,  bool showWeekNumbers,  bool showImportantDatesInMonth,  bool lockTimezone,  String? lockedTimezoneId,  int defaultReminderMinutes,  int allDayReminderMinutes,  bool notificationsEnabled,  bool contactsSyncEnabled,  String holidayCountryCode,  bool holidaysEnabled,  bool showIgnoredEvents,  bool showTasksInCalendar,  bool showNotesInCalendar,  bool weatherUseGps,  String? weatherManualCity,  double? weatherManualLat,  double? weatherManualLon,  WeatherUnit weatherUnit)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.localeCode,_that.firstDayOfWeek,_that.weekendDays,_that.showWeekNumbers,_that.showImportantDatesInMonth,_that.lockTimezone,_that.lockedTimezoneId,_that.defaultReminderMinutes,_that.allDayReminderMinutes,_that.notificationsEnabled,_that.contactsSyncEnabled,_that.holidayCountryCode,_that.holidaysEnabled,_that.showIgnoredEvents,_that.showTasksInCalendar,_that.showNotesInCalendar,_that.weatherUseGps,_that.weatherManualCity,_that.weatherManualLat,_that.weatherManualLon,_that.weatherUnit);case _:
  return null;

}
}

}

/// @nodoc


class _AppSettings implements AppSettings {
  const _AppSettings({this.themeMode = AppThemeMode.system, this.localeCode = AppLocaleCode.fr, this.firstDayOfWeek = 1,  List<int> weekendDays = const <int>[6, 7], this.showWeekNumbers = false, this.showImportantDatesInMonth = true, this.lockTimezone = false, this.lockedTimezoneId, this.defaultReminderMinutes = 10, this.allDayReminderMinutes = 540, this.notificationsEnabled = true, this.contactsSyncEnabled = false, this.holidayCountryCode = 'FR', this.holidaysEnabled = true, this.showIgnoredEvents = true, this.showTasksInCalendar = true, this.showNotesInCalendar = true, this.weatherUseGps = true, this.weatherManualCity, this.weatherManualLat, this.weatherManualLon, this.weatherUnit = WeatherUnit.celsius}): _weekendDays = weekendDays;
  

@override@JsonKey() final  AppThemeMode themeMode;
@override@JsonKey() final  AppLocaleCode localeCode;
@override@JsonKey() final  int firstDayOfWeek;
 final  List<int> _weekendDays;
@override@JsonKey() List<int> get weekendDays {
  if (_weekendDays is EqualUnmodifiableListView) return _weekendDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekendDays);
}

@override@JsonKey() final  bool showWeekNumbers;
@override@JsonKey() final  bool showImportantDatesInMonth;
@override@JsonKey() final  bool lockTimezone;
@override final  String? lockedTimezoneId;
@override@JsonKey() final  int defaultReminderMinutes;
@override@JsonKey() final  int allDayReminderMinutes;
@override@JsonKey() final  bool notificationsEnabled;
@override@JsonKey() final  bool contactsSyncEnabled;
@override@JsonKey() final  String holidayCountryCode;
@override@JsonKey() final  bool holidaysEnabled;
@override@JsonKey() final  bool showIgnoredEvents;
@override@JsonKey() final  bool showTasksInCalendar;
@override@JsonKey() final  bool showNotesInCalendar;
@override@JsonKey() final  bool weatherUseGps;
@override final  String? weatherManualCity;
@override final  double? weatherManualLat;
@override final  double? weatherManualLon;
@override@JsonKey() final  WeatherUnit weatherUnit;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.localeCode, localeCode) || other.localeCode == localeCode)&&(identical(other.firstDayOfWeek, firstDayOfWeek) || other.firstDayOfWeek == firstDayOfWeek)&&const DeepCollectionEquality().equals(other.weekendDays, _weekendDays)&&(identical(other.showWeekNumbers, showWeekNumbers) || other.showWeekNumbers == showWeekNumbers)&&(identical(other.showImportantDatesInMonth, showImportantDatesInMonth) || other.showImportantDatesInMonth == showImportantDatesInMonth)&&(identical(other.lockTimezone, lockTimezone) || other.lockTimezone == lockTimezone)&&(identical(other.lockedTimezoneId, lockedTimezoneId) || other.lockedTimezoneId == lockedTimezoneId)&&(identical(other.defaultReminderMinutes, defaultReminderMinutes) || other.defaultReminderMinutes == defaultReminderMinutes)&&(identical(other.allDayReminderMinutes, allDayReminderMinutes) || other.allDayReminderMinutes == allDayReminderMinutes)&&(identical(other.notificationsEnabled, notificationsEnabled) || other.notificationsEnabled == notificationsEnabled)&&(identical(other.contactsSyncEnabled, contactsSyncEnabled) || other.contactsSyncEnabled == contactsSyncEnabled)&&(identical(other.holidayCountryCode, holidayCountryCode) || other.holidayCountryCode == holidayCountryCode)&&(identical(other.holidaysEnabled, holidaysEnabled) || other.holidaysEnabled == holidaysEnabled)&&(identical(other.showIgnoredEvents, showIgnoredEvents) || other.showIgnoredEvents == showIgnoredEvents)&&(identical(other.showTasksInCalendar, showTasksInCalendar) || other.showTasksInCalendar == showTasksInCalendar)&&(identical(other.showNotesInCalendar, showNotesInCalendar) || other.showNotesInCalendar == showNotesInCalendar)&&(identical(other.weatherUseGps, weatherUseGps) || other.weatherUseGps == weatherUseGps)&&(identical(other.weatherManualCity, weatherManualCity) || other.weatherManualCity == weatherManualCity)&&(identical(other.weatherManualLat, weatherManualLat) || other.weatherManualLat == weatherManualLat)&&(identical(other.weatherManualLon, weatherManualLon) || other.weatherManualLon == weatherManualLon)&&(identical(other.weatherUnit, weatherUnit) || other.weatherUnit == weatherUnit));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,themeMode,localeCode,firstDayOfWeek,const DeepCollectionEquality().hash(_weekendDays),showWeekNumbers,showImportantDatesInMonth,lockTimezone,lockedTimezoneId,defaultReminderMinutes,allDayReminderMinutes,notificationsEnabled,contactsSyncEnabled,holidayCountryCode,holidaysEnabled,showIgnoredEvents,showTasksInCalendar,showNotesInCalendar,weatherUseGps,weatherManualCity,weatherManualLat,weatherManualLon,weatherUnit]);
}

@override
String toString() {
    return 'AppSettings(themeMode: $themeMode, localeCode: $localeCode, firstDayOfWeek: $firstDayOfWeek, weekendDays: $weekendDays, showWeekNumbers: $showWeekNumbers, showImportantDatesInMonth: $showImportantDatesInMonth, lockTimezone: $lockTimezone, lockedTimezoneId: $lockedTimezoneId, defaultReminderMinutes: $defaultReminderMinutes, allDayReminderMinutes: $allDayReminderMinutes, notificationsEnabled: $notificationsEnabled, contactsSyncEnabled: $contactsSyncEnabled, holidayCountryCode: $holidayCountryCode, holidaysEnabled: $holidaysEnabled, showIgnoredEvents: $showIgnoredEvents, showTasksInCalendar: $showTasksInCalendar, showNotesInCalendar: $showNotesInCalendar, weatherUseGps: $weatherUseGps, weatherManualCity: $weatherManualCity, weatherManualLat: $weatherManualLat, weatherManualLon: $weatherManualLon, weatherUnit: $weatherUnit)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 AppThemeMode themeMode, AppLocaleCode localeCode, int firstDayOfWeek, List<int> weekendDays, bool showWeekNumbers, bool showImportantDatesInMonth, bool lockTimezone, String? lockedTimezoneId, int defaultReminderMinutes, int allDayReminderMinutes, bool notificationsEnabled, bool contactsSyncEnabled, String holidayCountryCode, bool holidaysEnabled, bool showIgnoredEvents, bool showTasksInCalendar, bool showNotesInCalendar, bool weatherUseGps, String? weatherManualCity, double? weatherManualLat, double? weatherManualLon, WeatherUnit weatherUnit
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? localeCode = null,Object? firstDayOfWeek = null,Object? weekendDays = null,Object? showWeekNumbers = null,Object? showImportantDatesInMonth = null,Object? lockTimezone = null,Object? lockedTimezoneId = freezed,Object? defaultReminderMinutes = null,Object? allDayReminderMinutes = null,Object? notificationsEnabled = null,Object? contactsSyncEnabled = null,Object? holidayCountryCode = null,Object? holidaysEnabled = null,Object? showIgnoredEvents = null,Object? showTasksInCalendar = null,Object? showNotesInCalendar = null,Object? weatherUseGps = null,Object? weatherManualCity = freezed,Object? weatherManualLat = freezed,Object? weatherManualLon = freezed,Object? weatherUnit = null,}) {
  return _then(_AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as AppThemeMode,localeCode: null == localeCode ? _self.localeCode : localeCode // ignore: cast_nullable_to_non_nullable
as AppLocaleCode,firstDayOfWeek: null == firstDayOfWeek ? _self.firstDayOfWeek : firstDayOfWeek // ignore: cast_nullable_to_non_nullable
as int,weekendDays: null == weekendDays ? _self._weekendDays : weekendDays // ignore: cast_nullable_to_non_nullable
as List<int>,showWeekNumbers: null == showWeekNumbers ? _self.showWeekNumbers : showWeekNumbers // ignore: cast_nullable_to_non_nullable
as bool,showImportantDatesInMonth: null == showImportantDatesInMonth ? _self.showImportantDatesInMonth : showImportantDatesInMonth // ignore: cast_nullable_to_non_nullable
as bool,lockTimezone: null == lockTimezone ? _self.lockTimezone : lockTimezone // ignore: cast_nullable_to_non_nullable
as bool,lockedTimezoneId: freezed == lockedTimezoneId ? _self.lockedTimezoneId : lockedTimezoneId // ignore: cast_nullable_to_non_nullable
as String?,defaultReminderMinutes: null == defaultReminderMinutes ? _self.defaultReminderMinutes : defaultReminderMinutes // ignore: cast_nullable_to_non_nullable
as int,allDayReminderMinutes: null == allDayReminderMinutes ? _self.allDayReminderMinutes : allDayReminderMinutes // ignore: cast_nullable_to_non_nullable
as int,notificationsEnabled: null == notificationsEnabled ? _self.notificationsEnabled : notificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,contactsSyncEnabled: null == contactsSyncEnabled ? _self.contactsSyncEnabled : contactsSyncEnabled // ignore: cast_nullable_to_non_nullable
as bool,holidayCountryCode: null == holidayCountryCode ? _self.holidayCountryCode : holidayCountryCode // ignore: cast_nullable_to_non_nullable
as String,holidaysEnabled: null == holidaysEnabled ? _self.holidaysEnabled : holidaysEnabled // ignore: cast_nullable_to_non_nullable
as bool,showIgnoredEvents: null == showIgnoredEvents ? _self.showIgnoredEvents : showIgnoredEvents // ignore: cast_nullable_to_non_nullable
as bool,showTasksInCalendar: null == showTasksInCalendar ? _self.showTasksInCalendar : showTasksInCalendar // ignore: cast_nullable_to_non_nullable
as bool,showNotesInCalendar: null == showNotesInCalendar ? _self.showNotesInCalendar : showNotesInCalendar // ignore: cast_nullable_to_non_nullable
as bool,weatherUseGps: null == weatherUseGps ? _self.weatherUseGps : weatherUseGps // ignore: cast_nullable_to_non_nullable
as bool,weatherManualCity: freezed == weatherManualCity ? _self.weatherManualCity : weatherManualCity // ignore: cast_nullable_to_non_nullable
as String?,weatherManualLat: freezed == weatherManualLat ? _self.weatherManualLat : weatherManualLat // ignore: cast_nullable_to_non_nullable
as double?,weatherManualLon: freezed == weatherManualLon ? _self.weatherManualLon : weatherManualLon // ignore: cast_nullable_to_non_nullable
as double?,weatherUnit: null == weatherUnit ? _self.weatherUnit : weatherUnit // ignore: cast_nullable_to_non_nullable
as WeatherUnit,
  ));
}


}

// dart format on
