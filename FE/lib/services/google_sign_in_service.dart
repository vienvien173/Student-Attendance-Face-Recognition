import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
      'openid',
    ],

    // Android OAuth Client ID  (client_type = 1)
    clientId: "498660987682-lbon901caoftj73n0ugc9equ82mrb18t.apps.googleusercontent.com",

    // Web Client ID (client_type = 3) – BẮT BUỘC ĐỂ BACKEND VERIFY
    serverClientId: "498660987682-dfjn5jf5mt97peug8p411f4pmlqdn5o1.apps.googleusercontent.com",
  );

  Future<String?> signInAndGetIdToken() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) return null;

      final GoogleSignInAuthentication auth = await account.authentication;
      return auth.idToken;
    } catch (e) {
      print("Google Sign-In Error: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> getUserInfo() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) return null;

      return {
        "id": account.id,
        "name": account.displayName,
        "email": account.email,
        "avatar": account.photoUrl,
      };
    } catch (e) {
      print("Google info error: $e");
      return null;
    }
  }

  Future<bool> isSignedIn() async {
    return _googleSignIn.isSignedIn();
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }

  Future<void> disconnect() async {
    await _googleSignIn.disconnect();
  }
}
