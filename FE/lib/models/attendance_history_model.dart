import 'package:json_annotation/json_annotation.dart';

part 'attendance_history_model.g.dart';

@JsonSerializable()
class AttendanceHistory {
  final String id;
  final String className;
  final String sessionName;
  final String date;
  final String status; // present, absent, late

  AttendanceHistory({
    required this.id,
    required this.className,
    required this.sessionName,
    required this.date,
    required this.status,
  });

  factory AttendanceHistory.fromJson(Map<String, dynamic> json) =>
      _$AttendanceHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceHistoryToJson(this);
}
