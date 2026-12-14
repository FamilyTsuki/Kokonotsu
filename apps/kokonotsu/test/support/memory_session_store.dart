import 'package:kokonotsu/auth/session_store.dart';

class MemorySessionStore implements SessionStore {
  MemorySessionStore({this.token});

  String? token;

  @override
  Future<String?> readToken() async {
    return token;
  }

  @override
  Future<void> saveToken(String newToken) async {
    token = newToken;
  }

  @override
  Future<void> deleteToken() async {
    token = null;
  }
}
