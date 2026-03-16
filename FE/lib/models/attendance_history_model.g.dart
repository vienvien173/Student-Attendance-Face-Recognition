// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AttendanceHistory _$AttendanceHistoryFromJson(Map<String, dynamic> json) =>
    AttendanceHistory(
      id: json['id'] as String,
      className: json['className'] as String,
      sessionName: json['sessionName'] as String,
      date: json['date'] as String,
      status: json['status'] as String,
    );

Map<String, dynamic> _$AttendanceHistoryToJson(AttendanceHistory instance) =>
    <String, dynamic>{
      'id': instance.id,
      'className': instance.className,
      'sessionName': instance.sessionName,
      'date': instance.date,
      'status': instance.status,
    };
