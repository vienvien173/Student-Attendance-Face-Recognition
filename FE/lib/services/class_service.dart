import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/class_member_model.dart';
import '../models/class_model.dart';
import 'api_config.dart';

class ClassService {

  Future<List<ClassModel>> getMyClasses(String userId) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/class/user/$userId");
      final res = await http.get(url);

      print("GET /class/user/$userId => ${res.statusCode}");

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => ClassModel.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print("getMyClasses error: $e");
      return [];
    }
  }

  Future<bool> joinClass({
    required String classCode,
    required String userId,
    required String email,
  }) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/class/join");
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": classCode,
          "user_id": userId,
          "email": email,
        }),
      );

      print("POST /class/join => ${res.statusCode} - ${res.body}");

      return res.statusCode == 200;
    } catch (e) {
      print("joinClass error: $e");
      return false;
    }
  }

  Future<bool> createClass({
    required String className,
    required String ownerId,
  }) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/class/");
      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "class_name": className,
          "owner_id": ownerId,
        }),
      );

      print("POST /class => ${res.statusCode} - ${res.body}");

      return res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      print("createClass error: $e");
      return false;
    }
  }

  Future<ClassModel?> getClassDetail(int classId) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/class/$classId");
      final res = await http.get(url);

      print("GET /class/$classId => ${res.statusCode}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return ClassModel.fromJson(data);
      }

      return null;
    } catch (e) {
      print("getClassDetail error: $e");
      return null;
    }
  }
  Future<List<ClassMemberModel>> getClassMembers(int classId) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/class/$classId");
      final res = await http.get(url);

      print("GET /class/$classId => ${res.statusCode} - ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List members = data['members'] ?? [];
        return members
            .map((e) => ClassMemberModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      print("getClassMembers error: $e");
      return [];
    }
  }

}
