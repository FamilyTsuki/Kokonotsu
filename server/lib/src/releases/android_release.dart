const _versionNameField = 'version';
const _buildNumberField = 'build_number';
const _publishedAtField = 'published_at';
const _sizeField = 'size';
const _sha256Field = 'sha256';

/// Dernière version de l'app Android publiée sur le serveur.
class AndroidRelease {
  const AndroidRelease({
    required this.versionName,
    required this.buildNumber,
    required this.publishedAt,
    required this.size,
    required this.sha256,
  });

  factory AndroidRelease.fromJson(Map<String, Object?> json) {
    return AndroidRelease(
      versionName: json[_versionNameField]! as String,
      buildNumber: json[_buildNumberField]! as int,
      publishedAt: DateTime.parse(json[_publishedAtField]! as String),
      size: json[_sizeField]! as int,
      sha256: json[_sha256Field]! as String,
    );
  }

  /// Version lisible, par exemple `0.2.0`.
  final String versionName;

  /// Numéro de version Android, qui augmente à chaque publication.
  final int buildNumber;
  final DateTime publishedAt;

  /// Taille de l'APK en octets.
  final int size;

  /// Empreinte SHA-256 de l'APK, en hexadécimal.
  final String sha256;

  /// Nom proposé au téléchargement, par exemple `kokonotsu-0.2.0.apk`.
  String get fileName {
    return 'kokonotsu-$versionName.apk';
  }

  Map<String, Object?> toJson() {
    return {
      _versionNameField: versionName,
      _buildNumberField: buildNumber,
      _publishedAtField: publishedAt.toUtc().toIso8601String(),
      _sizeField: size,
      _sha256Field: sha256,
    };
  }
}
