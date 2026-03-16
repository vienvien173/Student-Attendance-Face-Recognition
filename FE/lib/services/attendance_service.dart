// lib/services/attendance_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/attendance_record_model.dart';
import 'api_config.dart';

class AttendanceService {
  Future<List<AttendanceRecord>> getAttendanceBySession(int sessionId) async {
    try {
      final url =
      Uri.parse("${ApiConfig.baseUrl}/attendance/session/$sessionId");
      final res = await http.get(url);

      print(
          "GET /attendance/session/$sessionId => ${res.statusCode} - ${res.body}");

      if (res.statusCode != 200) return [];

      final body = jsonDecode(res.body);

      List<dynamic> list = [];

      if (body is List) {
        // Trường hợp backend trả trực tiếp một list: [ {...}, {...} ]
        list = body;
      } else if (body is Map<String, dynamic>) {
        // Trường hợp backend trả dạng { "students": [...]} hoặc { "attendance": [...] }
        if (body['students'] is List) {
          list = body['students'] as List;
        } else if (body['attendance'] is List) {
          list = body['attendance'] as List;
        } else {
          print("Unexpected attendance response format: $body");
        }
      }

      return list
          .map((e) => AttendanceRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print("getAttendanceBySession error: $e");
      return [];
    }
  }
}
