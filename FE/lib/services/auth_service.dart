// lib/services/auth_service.dart
import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';
import 'api_config.dart';

class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile', 'openid'],
    // Web Client ID dùng cho backend verify
    serverClientId:
    "498660987682-dfjn5jf5mt97peug8p411f4pmlqdn5o1.apps.googleusercontent.com",
  );

  var currentUserId;
  


  /// forceAccountPicker = true => buộc Google hỏi lại tài khoản (nếu có nhiều account trên máy)
  Future<UserModel?> signIn({bool forceAccountPicker = false}) async {
    try {
      if (forceAccountPicker) {
        // Xóa link với account cũ để lần sau hỏi lại
        try {
          await _googleSignIn.disconnect();
        } catch (_) {}
        await _googleSignIn.signOut();
      }

      print("Bắt đầu Google Sign-In (force = $forceAccountPicker)...");
      final account = await _googleSignIn.signIn();

      if (account == null) {
        print(" Người dùng hủy / không chọn tài khoản");
        return null;
      }

      print("Đã chọn: ${account.email}");

      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null) {
        print(" idToken null");
        return null;
      }

      final res = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/auth/google"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"id_token": idToken}),
      );

      print("/auth/google: ${res.statusCode} - ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return UserModel.fromJson(data);
      }
      return null;
    } catch (e) {
      print(" Google Sign-In Error: $e");
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }

  Future<void> disconnect() async {
    await _googleSignIn.disconnect();
  }
}
