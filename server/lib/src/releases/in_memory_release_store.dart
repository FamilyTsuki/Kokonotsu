import 'android_release.dart';
import 'release_store.dart';

/// Version Android gardée en mémoire, pour les tests.
class InMemoryReleaseStore implements ReleaseStore {
  AndroidRelease? _release;
  List<int> _apk = const [];

  @override
  Future<AndroidRelease?> readAndroidRelease() async {
    return _release;
  }

  @override
  Stream<List<int>> readAndroidApk() {
    return Stream.value(_apk);
  }

  @override
  Future<void> saveAndroidRelease(AndroidRelease release, List<int> apk) async {
    _release = release;
    _apk = apk;
  }
}
