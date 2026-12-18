// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EventAttendee _$EventAttendeeFromJson(Map<String, dynamic> json) =>
    _EventAttendee(
      name: json['name'] as String?,
      email: json['email'] as String?,
      status:
          $enumDecodeNullable(
            _$AttendeeResponseStatusEnumMap,
            json['status'],
          ) ??
          AttendeeResponseStatus.none,
    );

Map<String, dynamic> _$EventAttendeeToJson(_EventAttendee instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'status': _$AttendeeResponseStatusEnumMap[instance.status]!,
    };

const _$AttendeeResponseStatusEnumMap = {
  AttendeeResponseStatus.accepted: 'accepted',
  AttendeeResponseStatus.declined: 'declined',
  AttendeeResponseStatus.tentative: 'tentative',
  AttendeeResponseStatus.pending: 'pending',
  AttendeeResponseStatus.none: 'none',
};
