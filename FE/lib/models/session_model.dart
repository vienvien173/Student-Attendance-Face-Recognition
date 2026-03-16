// lib/models/session_model.dart
class SessionModel {
  final int id;
  final int classId;
  final String? room;
  final DateTime sessionDate;

  SessionModel({
    required this.id,
    required this.classId,
    required this.sessionDate,
    this.room,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    return SessionModel(
      id: json["id"],
      classId: json["class_id"],
      room: json["room"],
      sessionDate: DateTime.parse(json["session_date"]),
    );
  }
}
