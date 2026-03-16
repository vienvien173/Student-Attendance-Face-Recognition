// lib/screens/teacher_session_attendance_page.dart

import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../models/class_session_model.dart';
import '../models/attendance_record_model.dart';
import '../services/attendance_service.dart';

class TeacherSessionAttendancePage extends StatefulWidget {
  final ClassModel classModel;
  final ClassSessionModel session;

  const TeacherSessionAttendancePage({
    super.key,
    required this.classModel,
    required this.session,
  });

  @override
  State<TeacherSessionAttendancePage> createState() =>
      _TeacherSessionAttendancePageState();
}

class _TeacherSessionAttendancePageState
    extends State<TeacherSessionAttendancePage> {
  final AttendanceService _attendanceService = AttendanceService();

  List<AttendanceRecord> records = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  Future<void> _loadAttendance() async {
    setState(() => loading = true);

    // Backend đã đảm bảo: mỗi user chỉ có 1 record (lần đầu)
    final data =
    await _attendanceService.getAttendanceBySession(widget.session.id);

    setState(() {
      records = data;
      loading = false;
    });
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'ON_TIME':
        return Colors.green;
      case 'LATE':
        return Colors.orange.shade700;
      case 'ABSENT':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'ON_TIME':
        return "Đúng giờ";
      case 'LATE':
        return "Trễ";
      case 'ABSENT':
        return "Vắng";
      default:
        return status;
    }
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.toLocal();
    return "${d.day.toString().padLeft(2, '0')}/"
        "${d.month.toString().padLeft(2, '0')}/"
        "${d.year}  "
        "${d.hour.toString().padLeft(2, '0')}:"
        "${d.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final s = widget.session;
    final c = widget.classModel;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Điểm danh • ${c.className}",
              style:
              const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              _formatDateTime(s.startTime),
              style:
              const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                colorScheme.primary,
                colorScheme.primary.withOpacity(0.9)
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primary.withOpacity(0.12),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: loading
              ? const Center(
            child:
            CircularProgressIndicator(color: Colors.white),
          )
              : records.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
            onRefresh: _loadAttendance,
            color: Colors.white,
            backgroundColor: colorScheme.primary,
            child: ListView.builder(
              padding:
              const EdgeInsets.fromLTRB(20, 120, 20, 40),
              itemCount: records.length,
              itemBuilder: (_, i) {
                final r = records[i];
                final statusColor = _statusColor(r.status);

                return Card(
                  elevation: 10,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  margin:
                  const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    leading: CircleAvatar(
                      radius: 32,
                      backgroundColor:
                      statusColor.withOpacity(0.15),
                      child: Text(
                        r.name.isNotEmpty
                            ? r.name[0].toUpperCase()
                            : "?",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                    title: Text(
                      r.name,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600),
                    ),
                    subtitle: Padding(
                      padding:
                      const EdgeInsets.only(top: 8),
                      child: Text(
                        "ID: ${r.userId} • Điểm danh lúc: ${r.time}",
                        style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 14),
                      ),
                    ),
                    trailing: Container(
                      padding:
                      const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10),
                      decoration: BoxDecoration(
                        color:
                        statusColor.withOpacity(0.15),
                        borderRadius:
                        BorderRadius.circular(20),
                        border: Border.all(
                            color: statusColor
                                .withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            r.status == 'ON_TIME'
                                ? Icons
                                .check_circle_rounded
                                : r.status == 'LATE'
                                ? Icons
                                .access_time_rounded
                                : Icons
                                .cancel_rounded,
                            color: statusColor,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _statusLabel(r.status),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight:
                              FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.how_to_reg_rounded,
                size: 90, color: Colors.white70),
          ),
          const SizedBox(height: 32),
          const Text(
            "Chưa có điểm danh",
            style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            "Sinh viên sẽ được điểm danh tự động\nkhi sử dụng tính năng nhận diện khuôn mặt",
            style:
            TextStyle(fontSize: 16, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
