import 'dart:io';

import 'package:flutter/services.dart';

const _updateChannel = MethodChannel('kokonotsu/updates');
const _installMethod = 'installApk';
const _pathArgument = 'path';

/// Lance l'installation d'un APK téléchargé.
abstract interface class UpdateInstaller {
  Future<void> install(File apk);
}

/// Passe par le code Android de l'app, qui demande confirmation à
/// l'utilisateur.
class AndroidUpdateInstaller implements UpdateInstaller {
  const AndroidUpdateInstaller();

  @override
  Future<void> install(File apk) async {
    await _updateChannel.invokeMethod<void>(_installMethod, {
      _pathArgument: apk.path,
    });
  }
}
