// lib/services/face_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'api_config.dart';

class FaceService {
  Future<Map<String, dynamic>?> registerFace({
    required String userId,
    required String imageBase64,
  }) async {
    final res = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/face/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": userId,
        "image_base64": imageBase64,
      }),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      print("Face register error: ${res.statusCode} - ${res.body}");
      return null;
    }
  }
}
