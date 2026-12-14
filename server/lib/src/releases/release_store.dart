import 'android_release.dart';

/// Endroit où le serveur garde la dernière version de l'app Android.
abstract interface class ReleaseStore {
  /// La dernière version publiée, ou `null` s'il n'y en a pas encore.
  Future<AndroidRelease?> readAndroidRelease();

  /// Le contenu de l'APK de la dernière version.
  Stream<List<int>> readAndroidApk();

  /// Remplace la dernière version par [release] et son APK [apk].
  Future<void> saveAndroidRelease(AndroidRelease release, List<int> apk);
}
