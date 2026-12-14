const _versionNameField = 'version';
const _buildNumberField = 'build_number';
const _sizeField = 'size';

/// Version de l'app Android publiée sur le serveur.
class AndroidReleaseInfo {
  const AndroidReleaseInfo({
    required this.versionName,
    required this.buildNumber,
    required this.size,
  });

  factory AndroidReleaseInfo.fromJson(Map<String, Object?> json) {
    return AndroidReleaseInfo(
      versionName: json[_versionNameField]! as String,
      buildNumber: json[_buildNumberField]! as int,
      size: json[_sizeField]! as int,
    );
  }

  final String versionName;
  final int buildNumber;

  /// Taille de l'APK en octets.
  final int size;
}
