import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';

import '../auth/session.dart';
import 'api_error_message.dart';

/// Base des écrans qui appellent le serveur : chargement, erreurs, session expirée.
abstract class ApiController extends ChangeNotifier {
  ApiController(this.session);

  final Session session;
  bool isLoading = false;
  String? errorMessage;

  @protected
  Future<void> runApiCall(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
    } on ApiException catch (error) {
      await _handleError(error);
    } on http.ClientException catch (error) {
      await _handleError(error);
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> _handleError(Object error) async {
    if (error is ApiException && error.isUnauthorized) {
      await session.expire();
      return;
    }
    errorMessage = describeApiError(error);
  }
}
