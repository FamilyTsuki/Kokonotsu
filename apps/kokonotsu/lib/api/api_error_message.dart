import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';

const _unreachableServerMessage = 'Serveur injoignable.';

/// Message lisible pour une erreur d'appel au serveur.
String describeApiError(Object error) {
  if (error is ApiException) {
    return error.message;
  }
  if (error is http.ClientException) {
    return _unreachableServerMessage;
  }
  throw error;
}
