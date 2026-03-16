// lib/services/session_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/class_session_model.dart';
import 'api_config.dart';

class SessionService {
  /// Lấy danh sách buổi học của 1 lớp
  Future<List<ClassSessionModel>> getSessionsByClass(int classId) async {
    try {
      final url =
      Uri.parse("${ApiConfig.baseUrl}/session/class/$classId");
      final res = await http.get(url);

      print("GET /session/class/$classId => ${res.statusCode} - ${res.body}");

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body) as List;
        return data
            .map((e) => ClassSessionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      print("getSessionsByClass error: $e");
      return [];
    }
  }

  /// Tạo buổi học mới
  Future<bool> createSession({
    required int classId,
    String? room,
    required DateTime startDateTime,
    String? sessionTitle,
  }) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/session/create");

      final body = {
        "class_id": classId,
        "room": room,
        "start_time": startDateTime.toIso8601String(),
        "session_title": sessionTitle,
      };

      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      print("POST /session/create => ${res.statusCode} - ${res.body}");

      return res.statusCode == 200;
    } catch (e) {
      print("createSession error: $e");
      return false;
    }
  }
}
