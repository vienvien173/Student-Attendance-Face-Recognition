// lib/models/class_model.dart
class ClassModel {
  final int id;
  final String className;
  final String classCode;
  final String ownerId;
  final int memberCount;

  ClassModel({
    required this.id,
    required this.className,
    required this.classCode,
    required this.ownerId,
    required this.memberCount,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: json["id"],
      className: json["class_name"],
      classCode: json["class_code"],
      ownerId: json["owner_id"],
      memberCount: json["member_count"] ?? 0,
    );
  }
}
