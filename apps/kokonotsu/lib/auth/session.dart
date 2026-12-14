import 'package:flutter/foundation.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';

import 'server_address.dart';
import 'session_store.dart';

enum SessionStatus { unknown, signedOut, signedIn }

/// État de connexion de l'app.
class Session extends ChangeNotifier {
  Session({required this.apiClient, required this.store});

  final ApiClient apiClient;
  final SessionStore store;
  SessionStatus status = SessionStatus.unknown;

  /// Reprend la session enregistrée au lancement précédent, s'il y en a une.
  Future<void> restore() async {
    final savedAddress = await store.readServerAddress();
    if (savedAddress != null) {
      apiClient.baseUrl = Uri.parse(savedAddress);
    }
    final token = await store.readToken();
    if (token == null) {
      _setStatus(SessionStatus.signedOut);
      return;
    }
    apiClient.token = token;
    _setStatus(SessionStatus.signedIn);
  }

  /// Adresse du serveur utilisé, sans `/` à la fin.
  String get serverAddress {
    return apiClient.baseUrl.toString();
  }

  /// Se connecte au serveur [serverAddress], qui devient celui de l'app.
  /// Lance une [FormatException] si l'adresse n'est pas valide.
  Future<void> login({
    required String serverAddress,
    required String password,
  }) async {
    final address = parseServerAddress(serverAddress);
    apiClient.baseUrl = address;
    final token = await apiClient.login(password);
    apiClient.token = token;
    await store.saveServerAddress(address.toString());
    await store.saveToken(token);
    _setStatus(SessionStatus.signedIn);
  }

  Future<void> logout() async {
    try {
      await apiClient.logout();
    } on ApiException catch (error) {
      if (!error.isUnauthorized) {
        rethrow;
      }
    }
    await expire();
  }

  /// Oublie un token que le serveur n'accepte plus.
  Future<void> expire() async {
    apiClient.token = null;
    await store.deleteToken();
    _setStatus(SessionStatus.signedOut);
  }

  void _setStatus(SessionStatus newStatus) {
    status = newStatus;
    notifyListeners();
  }
}
