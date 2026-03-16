// lib/screens/student_home_page.dart
import 'package:face_attend/screens/profile_page.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../models/class_model.dart';
import '../services/class_service.dart';
import '../services/auth_service.dart';
import 'class_sessions_page.dart';
import 'join_class_dialog.dart';
import 'login_page.dart';

class StudentHomePage extends StatefulWidget {
  final UserModel user;

  const StudentHomePage({super.key, required this.user});

  @override
  State<StudentHomePage> createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  final ClassService _classService = ClassService();
  final AuthService _authService = AuthService();

  List<ClassModel> classes = [];
  bool loading = true;
  late String displayName;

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
      classes = data;
      loading = false;
    });
  }

  Future<void> _openProfile() async {
    final newName = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => ProfilePage(user: widget.user)),
    );

    if (newName != null && newName.isNotEmpty) {
      setState(() {
        displayName = newName;
      });
    }
  }

  Future<void> _openJoinClassDialog() async {
    final joined = await showDialog<bool>(
      context: context,
      builder: (_) => JoinClassDialog(
        userId: widget.user.userId,
        email: widget.user.email,
      ),
    );

    if (joined == true) {
      _loadClasses();
    }
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: Text(
          "Xin chào, $displayName ",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_rounded),
            tooltip: "Hồ sơ",
            onPressed: _openProfile,
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: "Đăng xuất",
            onPressed: _logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openJoinClassDialog,
        elevation: 8,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        icon: const Icon(Icons.group_add_rounded),
        label: const Text("Tham gia lớp", style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primary.withOpacity(0.8),
              colorScheme.primary.withOpacity(0.4),
              colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 80), // Đẩy nội dung xuống dưới AppBar trong suốt

              // Tiêu đề chính
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "Các lớp học của bạn",
                  style: textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    shadows: [const Shadow(blurRadius: 10, color: Colors.black26)],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Nội dung danh sách lớp
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : classes.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: classes.length,
                  itemBuilder: (context, i) {
                    final c = classes[i];
                    return _buildClassCard(c, colorScheme, textTheme);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.class_rounded,
            size: 80,
            color: Colors.white70,
          ),
          const SizedBox(height: 24),
          Text(
            "Bạn chưa tham gia lớp học nào",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Nhấn nút + để tham gia lớp ngay!",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassCard(ClassModel c, ColorScheme colorScheme, TextTheme textTheme) {
    return Card(
      elevation: 8,
      shadowColor: Colors.black26,
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [colorScheme.surface, colorScheme.surfaceVariant.withOpacity(0.5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: CircleAvatar(
            radius: 28,
            backgroundColor: colorScheme.primary.withOpacity(0.2),
            child: Text(
              c.className.substring(0, 2).toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
                fontSize: 16,
              ),
            ),
          ),
          title: Text(
            c.className,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text("Mã lớp: ${c.classCode}", style: textTheme.bodySmall),
              Text("Thành viên: ${c.memberCount} ", style: textTheme.bodySmall),
            ],
          ),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ClassSessionsPage(user: widget.user, classModel: c),
              ),
            );
          },
        ),
      ),
    );
  }
}