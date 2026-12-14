import 'package:kokonotsu/auth/token_store.dart';

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore({this.token});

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
