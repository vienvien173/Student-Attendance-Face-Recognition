class AttendanceRecord {
  final String userId;
  final String name;
  final String time;
  final String status;

  AttendanceRecord({
    required this.userId,
    required this.name,
    required this.time,
    required this.status,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'];
    return AttendanceRecord(
      userId: json['user_id'] ?? '',
      name: json['name'] ?? '',
      time: json['time'] ?? '',
      status: (json['status'] ?? 'ABSENT').toString(),
    );
  }
}
