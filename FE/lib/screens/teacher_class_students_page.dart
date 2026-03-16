// lib/screens/teacher_class_students_page.dart

import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../models/class_member_model.dart';
import '../services/class_service.dart';

class TeacherClassStudentsPage extends StatefulWidget {
  final ClassModel classModel;

  const TeacherClassStudentsPage({super.key, required this.classModel});

  @override
  State<TeacherClassStudentsPage> createState() => _TeacherClassStudentsPageState();
}

class _TeacherClassStudentsPageState extends State<TeacherClassStudentsPage> {
  final ClassService _classService = ClassService();
  List<ClassMemberModel> members = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() => loading = true);
    final data = await _classService.getClassMembers(widget.classModel.id);
    setState(() {
      members = data;
      loading = false;
    });
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'teacher':
        return 'Giảng viên';
      case 'student':
      default:
        return 'Sinh viên';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.classModel.className,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colorScheme.primary, colorScheme.primary.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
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
              colorScheme.primary.withOpacity(0.08),
              Colors.transparent,
            ],
          ),
        ),
        child: loading
            ? const Center(
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation(Colors.deepPurple),
          ),
        )
            : members.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline_rounded, size: 90, color: Colors.grey[400]),
              const SizedBox(height: 24),
              Text(
                "Chưa có thành viên",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              Text(
                "Sinh viên sẽ xuất hiện khi tham gia bằng mã lớp",
                style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        )
            : RefreshIndicator(
          onRefresh: _loadMembers,
          color: colorScheme.primary,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
            itemCount: members.length,
            itemBuilder: (_, i) {
              final m = members[i];
              final isTeacher = m.role == 'teacher';

              return Card(
                elevation: 6,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: isTeacher
                        ? Colors.deepPurple.shade100
                        : colorScheme.primary.withOpacity(0.15),
                    child: Text(
                      m.name.isNotEmpty ? m.name[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isTeacher ? Colors.deepPurple.shade700 : colorScheme.primary,
                      ),
                    ),
                  ),
                  title: Text(
                    m.name,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      "ID: ${m.userId}",
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isTeacher ? Colors.deepPurple.shade100 : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _roleLabel(m.role),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isTeacher ? Colors.deepPurple.shade800 : Colors.green.shade800,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}