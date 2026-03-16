// lib/screens/teacher_home_page.dart

import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/class_model.dart';
import '../services/class_service.dart';
import '../services/auth_service.dart';

import 'teacher_class_sessions_page.dart';
import 'teacher_class_students_page.dart';
import 'login_page.dart';
import 'profile_page.dart';

class TeacherHomePage extends StatefulWidget {
  final UserModel user;
  const TeacherHomePage({super.key, required this.user});

  @override
  State<TeacherHomePage> createState() => _TeacherHomePageState();
}

class _TeacherHomePageState extends State<TeacherHomePage> {
  final ClassService _classService = ClassService();
  final AuthService _authService = AuthService();

  List<ClassModel> classes = [];
  bool loading = true;
  String displayName = "";

  @override
  void initState() {
    super.initState();
    displayName = widget.user.name;
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    setState(() => loading = true);
    final data = await _classService.getMyClasses(widget.user.userId);
    setState(() {
      classes = data.where((c) => c.ownerId == widget.user.userId).toList();
      loading = false;
    });
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginPage(),
        transitionsBuilder: (_, a, __, c) =>
            FadeTransition(opacity: a, child: c),
      ),
          (route) => false,
    );
  }

  Future<void> _openProfile() async {
    final newName = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => ProfilePage(user: widget.user)),
    );
    if (newName != null && newName.isNotEmpty && mounted) {
      setState(() => displayName = newName);
    }
  }

  Future<void> _showCreateClassDialog() async {
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CreateClassDialog(ownerId: widget.user.userId),
    );
    if (created == true) _loadClasses();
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Xin chào,", style: TextStyle(fontSize: 15)),
            Text(displayName,
                style:
                const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.person_rounded), onPressed: _openProfile),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _logout),
          const SizedBox(width: 8),
        ],
      ),

      floatingActionButton: FloatingActionButton.large(
        heroTag: "create_class",
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 12,
        onPressed: _showCreateClassDialog,
        child: const Icon(Icons.add_rounded, size: 36),
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primary,
              colorScheme.primary.withOpacity(0.8),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: loading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : classes.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
            onRefresh: _loadClasses,
            color: Colors.white,
            backgroundColor: colorScheme.primary,
            child: ListView.builder(
              padding:
              const EdgeInsets.fromLTRB(20, 120, 20, 100),
              itemCount: classes.length,
              itemBuilder: (_, i) => _ClassCard(
                classModel: classes[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TeacherClassSessionsPage(
                        user: widget.user, classModel: classes[i]),
                  ),
                ),
                onViewStudents: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => TeacherClassStudentsPage(
                          classModel: classes[i])),
                ),
              ),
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
            child: Icon(Icons.school_rounded,
                size: 90, color: Colors.white.withOpacity(0.9)),
          ),
          const SizedBox(height: 32),
          const Text(
            "Chưa có lớp học nào",
            style: TextStyle(
                fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            "Nhấn nút để tạo lớp đầu tiên",
            style: TextStyle(fontSize: 17, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// ======================= CARD LỚP HỌC =======================
class _ClassCard extends StatelessWidget {
  final ClassModel classModel;
  final VoidCallback onTap;
  final VoidCallback onViewStudents;

  const _ClassCard({
    required this.classModel,
    required this.onTap,
    required this.onViewStudents,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor:
                      Theme.of(context).colorScheme.primary.withOpacity(0.15),
                      child: Icon(Icons.class_rounded,
                          size: 32,
                          color: Theme.of(context).colorScheme.primary),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        classModel.className,
                        style: const TextStyle(
                            fontSize: 23, fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  "Mã lớp: ${classModel.classCode}",
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    FilledButton.tonal(
                      onPressed: onViewStudents,
                      child: Row(
                        children: [
                          const Icon(Icons.people_rounded, size: 20),
                          const SizedBox(width: 8),
                          Text("${classModel.memberCount} thành viên"),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.grey[500], size: 20),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================= DIALOG TẠO LỚP =======================
class _CreateClassDialog extends StatefulWidget {
  final String ownerId;

  const _CreateClassDialog({required this.ownerId});

  @override
  State<_CreateClassDialog> createState() => _CreateClassDialogState();
}

class _CreateClassDialogState extends State<_CreateClassDialog>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _classService = ClassService();
  bool _saving = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _scaleAnim = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutBack),
    );
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _createClass() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final success = await _classService.createClass(
      className: _nameController.text.trim(),
      ownerId: widget.ownerId,  // ✔ FIXED
    );

    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context, success);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 12),
              Text("Tạo lớp thành công!",
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text("Tạo lớp học mới",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        content: Form(
          key: _formKey,
          child: TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: "Tên lớp học",
              prefixIcon: const Icon(Icons.class_rounded),
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (v) =>
            v == null || v.trim().isEmpty ? "Nhập tên lớp" : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          ElevatedButton.icon(
            onPressed: _saving ? null : _createClass,
            icon: _saving
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: Colors.white),
            )
                : const Icon(Icons.check),
            label: Text(_saving ? "Đang tạo..." : "Tạo lớp"),
          ),
        ],
      ),
    );
  }
}
