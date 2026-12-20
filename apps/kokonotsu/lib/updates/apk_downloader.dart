import 'dart:io';

import 'package:http/http.dart' as http;

const _okStatus = 200;

/// Téléchargement raté : serveur en erreur ou fichier incomplet.
class DownloadException implements Exception {
  const DownloadException(this.message);

  final String message;
}

/// Télécharge l'APK de [url] dans [target], en annonçant l'avancement de 0
/// à 1. Vérifie que le fichier fait [expectedSize] octets.
Future<void> downloadApk({
  required http.Client httpClient,
  required Uri url,
  required File target,
  required int expectedSize,
  required void Function(double progress) onProgress,
}) async {
  final response = await httpClient.send(http.Request('GET', url));
  if (response.statusCode != _okStatus) {
    throw DownloadException(
      'Le serveur a répondu ${response.statusCode} au téléchargement.',
    );
  }

  final output = target.openWrite();
  var receivedSize = 0;
  try {
    await for (final chunk in response.stream) {
      output.add(chunk);
      receivedSize += chunk.length;
      onProgress(receivedSize / expectedSize);
    }
  } finally {
    await output.close();
  }

  if (receivedSize != expectedSize) {
    throw DownloadException(
      'Téléchargement incomplet : $receivedSize octets sur $expectedSize.',
    );
  }
}
