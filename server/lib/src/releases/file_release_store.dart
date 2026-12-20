import 'dart:convert';
import 'dart:io';

import 'android_release.dart';
import 'release_store.dart';

const _releaseFileName = 'android.json';
const _apkFileName = 'kokonotsu.apk';
const _temporarySuffix = '.part';

/// Version Android gardée dans un dossier : `android.json` et
/// `kokonotsu.apk`.
class FileReleaseStore implements ReleaseStore {
  FileReleaseStore(this.directory);

  final Directory directory;

  File get _releaseFile {
    return File('${directory.path}/$_releaseFileName');
  }

  File get _apkFile {
    return File('${directory.path}/$_apkFileName');
  }

  @override
  Future<AndroidRelease?> readAndroidRelease() async {
    if (!await _releaseFile.exists()) {
      return null;
    }
    final json = jsonDecode(await _releaseFile.readAsString());
    return AndroidRelease.fromJson(json as Map<String, Object?>);
  }

  @override
  Stream<List<int>> readAndroidApk() {
    return _apkFile.openRead();
  }

  /// Écrit d'abord des fichiers temporaires, puis les renomme : un appareil
  /// qui télécharge pendant la publication ne reçoit jamais un APK à moitié
  /// écrit.
  @override
  Future<void> saveAndroidRelease(AndroidRelease release, List<int> apk) async {
    await directory.create(recursive: true);
    final temporaryApk = File('${_apkFile.path}$_temporarySuffix');
    await temporaryApk.writeAsBytes(apk, flush: true);
    final temporaryRelease = File('${_releaseFile.path}$_temporarySuffix');
    await temporaryRelease.writeAsString(
      jsonEncode(release.toJson()),
      flush: true,
    );
    await temporaryApk.rename(_apkFile.path);
    await temporaryRelease.rename(_releaseFile.path);
  }
}
