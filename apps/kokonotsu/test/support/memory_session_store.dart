import 'package:kokonotsu/auth/session_store.dart';

class MemorySessionStore implements SessionStore {
  MemorySessionStore({this.token, this.serverAddress});

  String? token;
  String? serverAddress;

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

  @override
  Future<String?> readServerAddress() async {
    return serverAddress;
  }

  @override
  Future<void> saveServerAddress(String address) async {
    serverAddress = address;
  }
}
