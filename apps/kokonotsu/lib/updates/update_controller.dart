import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';

import '../api/api_error_message.dart';
import 'apk_downloader.dart';
import 'update_installer.dart';

const _downloadedApkName = 'kokonotsu-update.apk';

enum UpdateStatus {
  /// Pas encore vérifié.
  unknown,
  checking,
  upToDate,
  available,
  downloading,

  /// Android a pris le relais et demande confirmation.
  installing,
  failed,
}

/// Cherche une version plus récente de l'app sur le serveur, la télécharge et
/// lance son installation.
class UpdateController extends ChangeNotifier {
  UpdateController({
    required this.apiClient,
    required this.httpClient,
    required this.installer,
    required this.downloadDirectory,
    required this.installedBuildNumber,
  });

  final ApiClient apiClient;
  final http.Client httpClient;
  final UpdateInstaller installer;

  /// Dossier où ranger l'APK téléchargé.
  final Future<Directory> Function() downloadDirectory;

  /// Numéro de la version installée.
  final int installedBuildNumber;

  UpdateStatus status = UpdateStatus.unknown;

  /// Version plus récente trouvée sur le serveur.
  AndroidReleaseInfo? availableRelease;

  /// Avancement du téléchargement, de 0 à 1.
  double downloadProgress = 0;

  /// Pourquoi la dernière vérification ou installation a échoué.
  String? problem;

  bool get hasUpdate {
    return availableRelease != null;
  }

  Future<void> check() async {
    _setStatus(UpdateStatus.checking);
    try {
      final release = await apiClient.readAndroidRelease();
      _applyRelease(release);
    } on ApiException catch (error) {
      _fail(error.message);
    } on http.ClientException {
      _fail(unreachableServerMessage);
    }
  }

  Future<void> install() async {
    final release = availableRelease;
    if (release == null) {
      return;
    }
    downloadProgress = 0;
    _setStatus(UpdateStatus.downloading);
    try {
      final apk = File(
        '${(await downloadDirectory()).path}/$_downloadedApkName',
      );
      await downloadApk(
        httpClient: httpClient,
        url: apiClient.androidApkUrl(release.buildNumber),
        target: apk,
        expectedSize: release.size,
        onProgress: _setDownloadProgress,
      );
      await installer.install(apk);
      _setStatus(UpdateStatus.installing);
    } on DownloadException catch (error) {
      _fail(error.message);
    } on http.ClientException {
      _fail(unreachableServerMessage);
    } on FileSystemException catch (error) {
      _fail('Impossible d\'enregistrer la mise à jour : ${error.message}');
    } on PlatformException catch (error) {
      _fail('Android refuse l\'installation : ${error.message}');
    }
  }

  void _applyRelease(AndroidReleaseInfo? release) {
    problem = null;
    if (release == null || release.buildNumber <= installedBuildNumber) {
      availableRelease = null;
      _setStatus(UpdateStatus.upToDate);
      return;
    }
    availableRelease = release;
    _setStatus(UpdateStatus.available);
  }

  void _setDownloadProgress(double progress) {
    downloadProgress = progress;
    notifyListeners();
  }

  void _fail(String message) {
    problem = message;
    _setStatus(UpdateStatus.failed);
  }

  void _setStatus(UpdateStatus newStatus) {
    status = newStatus;
    notifyListeners();
  }
}
