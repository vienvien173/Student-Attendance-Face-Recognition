// lib/models/class_session_model.dart

class ClassSessionModel {
  final int id;
  final int classId;
  final String? room;
  final DateTime startTime;
  final String? title; // tên buổi học do GV nhập

  ClassSessionModel({
    required this.id,
    required this.classId,
    required this.startTime,
    this.room,
    this.title,
  });

  factory ClassSessionModel.fromJson(Map<String, dynamic> json) {
    return ClassSessionModel(
      id: json['id'] as int,
      classId: json['class_id'] as int,
      room: json['room'] as String?,
      // nếu backend trả 'start_time'
      startTime: DateTime.parse(json['start_time'] as String),
      // nếu backend dùng 'session_title'
      title: json['session_title'] as String?,
    );
  }
}
