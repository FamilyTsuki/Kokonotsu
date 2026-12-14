/// Version de l'app, la même que dans `pubspec.yaml`.
class AppVersion {
  const AppVersion({required this.name, required this.buildNumber});

  /// Version lisible, par exemple `0.1.0`.
  final String name;

  /// Numéro qui augmente à chaque version publiée.
  final int buildNumber;

  String get label {
    return '$name ($buildNumber)';
  }
}

/// Version installée. Un test vérifie qu'elle suit `pubspec.yaml`.
const appVersion = AppVersion(name: '0.2.0', buildNumber: 2);
