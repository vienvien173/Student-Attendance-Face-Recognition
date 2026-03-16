class ClassMemberModel {
  final String userId;
  final String name;
  final String role;

  ClassMemberModel({
    required this.userId,
    required this.name,
    required this.role,
  });

  factory ClassMemberModel.fromJson(Map<String, dynamic> json) {
    return ClassMemberModel(
      userId: json['user_id'] as String,
      name: json['name'] as String,
      role: json['role'] as String,
    );
  }
}
