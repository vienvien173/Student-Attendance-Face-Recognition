// lib/services/user_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';
import 'api_config.dart';

class UserService {
  Future<UserModel?> getUser(String userId) async {
    final res = await http.get(
      Uri.parse("${ApiConfig.baseUrl}/users/$userId"),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return UserModel.fromJson(data);
    }
    return null;
  }

  Future<UserModel?> updateUser({
    required String userId,
    required String name,
  }) async {
    final res = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/users/$userId"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return UserModel.fromJson(data);
    }
    return null;
  }
}
