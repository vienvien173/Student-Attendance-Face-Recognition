// lib/screens/class_sessions_page.dart
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/class_model.dart';
import '../models/class_session_model.dart';
import '../services/session_service.dart';
import 'attendance_camera_page.dart';

class ClassSessionsPage extends StatefulWidget {
  final UserModel user;
  final ClassModel classModel;

  const ClassSessionsPage({
    super.key,
    required this.user,
    required this.classModel,
  });

  @override
  State<ClassSessionsPage> createState() => _ClassSessionsPageState();
}

class _ClassSessionsPageState extends State<ClassSessionsPage>
    with AutomaticKeepAliveClientMixin {
  final SessionService _sessionService = SessionService();
  List<ClassSessionModel> sessions = [];
  bool loading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => loading = true);
    final data = await _sessionService.getSessionsByClass(widget.classModel.id);
    data.sort((a, b) => b.startTime.compareTo(a.startTime)); // mới nhất lên đầu
    setState(() {
      sessions = data;
      loading = false;
    });
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final local = dt.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(local.year, local.month, local.day);

    String dayLabel;
    if (date == today) {
      dayLabel = "Hôm nay";
    } else if (date == today.subtract(const Duration(days: 1))) {
      dayLabel = "Hôm qua";
    } else {
      dayLabel = "${local.day}/${local.month}";
    }

    final time = "${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}";
    return "$dayLabel • $time";
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final c = widget.classModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(c.className),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadSessions,
            tooltip: "Làm mới",
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadSessions,
        color: colorScheme.primary,
        child: loading
            ? Center(
          child: CircularProgressIndicator(color: colorScheme.primary),
        )
            : sessions.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: sessions.length,
          itemBuilder: (context, i) {
            final s = sessions[i];
            final isToday = DateTime.now().day == s.startTime.toLocal().day &&
                DateTime.now().month == s.startTime.toLocal().month;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Card(
                elevation: 8,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AttendanceCameraPage(
                        user: widget.user,
                        classId: c.id,
                        sessionId: s.id,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        // Icon + ngày
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isToday
                                ? colorScheme.primary
                                : colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Text(
                                s.startTime.toLocal().day.toString(),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: isToday ? Colors.white : colorScheme.primary,
                                ),
                              ),
                              Text(
                                _monthAbbr(s.startTime.toLocal().month),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isToday ? Colors.white70 : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Nội dung chính
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.title?.isNotEmpty == true
                                    ? s.title!
                                    : "Buổi học",
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _formatDateTime(s.startTime),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: isToday
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                                  fontWeight: isToday ? FontWeight.w600 : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.meeting_room_outlined,
                                      size: 16, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    s.room ?? "Phòng",
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Nút điểm danh
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.face_retouching_natural_rounded,
                                color: colorScheme.primary,
                                size: 28,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Điểm danh",
                                style: TextStyle(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_rounded,
              size: 88,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 24),
            Text(
              "Chưa có buổi học nào",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Giảng viên sẽ tạo lịch học sớm thôi!\nKéo xuống để làm mới",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  String _monthAbbr(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}