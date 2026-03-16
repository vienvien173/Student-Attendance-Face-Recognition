// lib/screens/teacher_class_sessions_page.dart


import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/class_model.dart';
import '../models/class_session_model.dart';
import '../services/session_service.dart';
import 'teacher_session_attendance_page.dart';

class TeacherClassSessionsPage extends StatefulWidget {
  final UserModel user;
  final ClassModel classModel;

  const TeacherClassSessionsPage({
    super.key,
    required this.user,
    required this.classModel,
  });

  @override
  State<TeacherClassSessionsPage> createState() => _TeacherClassSessionsPageState();
}

class _TeacherClassSessionsPageState extends State<TeacherClassSessionsPage> {
  final SessionService _sessionService = SessionService();
  List<ClassSessionModel> sessions = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => loading = true);
    final data = await _sessionService.getSessionsByClass(widget.classModel.id);
    data.sort((a, b) => a.startTime.compareTo(b.startTime));
    setState(() {
      sessions = data;
      loading = false;
    });
  }

  Future<void> _openCreateSessionDialog() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => _CreateSessionDialog(classId: widget.classModel.id),
    );
    if (created == true) _loadSessions();
  }

  String _formatDateTime(DateTime dt) {
    final d = dt.toLocal();
    return "${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}  ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}";
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          widget.classModel.className,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [colorScheme.primary, colorScheme.primary.withOpacity(0.85)],
            ),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 12,
        highlightElevation: 20,
        onPressed: _openCreateSessionDialog,
        icon: const Icon(Icons.add_rounded, size: 28),
        label: const Text("Tạo buổi học", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : sessions.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
            onRefresh: _loadSessions,
            color: Colors.white,
            backgroundColor: colorScheme.primary,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 120, 20, 100),
              itemCount: sessions.length,
              itemBuilder: (_, i) {
                final s = sessions[i];
                final isPast = s.startTime.isBefore(DateTime.now());

                return Card(
                  elevation: 8,
                  shadowColor: Colors.black26,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  margin: const EdgeInsets.only(bottom: 18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TeacherSessionAttendancePage(
                          classModel: widget.classModel,
                          session: s,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isPast
                                  ? Colors.grey.shade200
                                  : colorScheme.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.event_note_rounded,
                              size: 32,
                              color: isPast ? Colors.grey.shade600 : colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.title?.isNotEmpty == true
                                      ? s.title!
                                      : "Buổi học – ${_formatDateTime(s.startTime)}",
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Thời gian: ${_formatDateTime(s.startTime)}",
                                  style: TextStyle(color: Colors.grey[700], fontSize: 15),
                                ),
                                if (s.room != null && s.room?.isNotEmpty == true) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    "Phòng: ${s.room}",
                                    style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.grey[400],
                            size: 20,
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
            child: Icon(Icons.event_busy_rounded, size: 90, color: Colors.white70),
          ),
          const SizedBox(height: 32),
          const Text(
            "Chưa có buổi học nào",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            "Nhấn nút + để tạo buổi học đầu tiên",
            style: TextStyle(fontSize: 16, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ============================
// DIALOG TẠO BUỔI HỌC – SIÊU SANG
// ============================
class _CreateSessionDialog extends StatefulWidget {
  final int classId;
  const _CreateSessionDialog({required this.classId});

  @override
  State<_CreateSessionDialog> createState() => _CreateSessionDialogState();
}

class _CreateSessionDialogState extends State<_CreateSessionDialog> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _roomController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final SessionService _sessionService = SessionService();

  bool saving = false;
  DateTime? _selectedDateTime;

  late final AnimationController _anim;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _scale = Tween<double>(begin: 0.85, end: 1.0)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutBack));
    _anim.forward();
  }

  @override
  void dispose() {
    _roomController.dispose();
    _titleController.dispose();
    _anim.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return "Chọn thời gian buổi học";
    final d = dt.toLocal();
    return "${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}   ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}";
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => saving = true);

    final ok = await _sessionService.createSession(
      classId: widget.classId,
      room: _roomController.text.trim().isEmpty ? null : _roomController.text.trim(),
      startDateTime: _selectedDateTime ?? DateTime.now(),
      sessionTitle: _titleController.text.trim().isEmpty ? null : _titleController.text.trim(),
    );

    if (!mounted) return;
    setState(() => saving = false);

    Navigator.pop(context, ok);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? "Tạo buổi học thành công!" : "Tạo buổi học thất bại"),
        backgroundColor: ok ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 30,
        shadowColor: Colors.black38,
        title: const Text("Tạo buổi học mới", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: "Tên buổi học",
                  hintText: "VD: Buổi 1, Thực hành 2...",
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
                  ),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? "Vui lòng nhập tên buổi học" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _roomController,
                decoration: InputDecoration(
                  labelText: "Phòng học (không bắt buộc)",
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  side: BorderSide(color: Theme.of(context).colorScheme.primary),
                ),
                onPressed: _pickDateTime,
                icon: const Icon(Icons.access_time_rounded),
                label: Text(
                  _formatDateTime(_selectedDateTime),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.pop(context, false),
            child: const Text("Hủy", style: TextStyle(fontSize: 16)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            onPressed: saving ? null : _submit,
            icon: saving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : const Icon(Icons.check),
            label: Text(saving ? "Đang tạo..." : "Tạo buổi học"),
          ),
        ],
      ),
    );
  }
}