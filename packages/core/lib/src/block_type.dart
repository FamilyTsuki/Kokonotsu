/// Contrat que chaque type de bloc doit respecter.
abstract class BlockType {
  /// Identifiant stable du type, par exemple `tasks`.
  String get id;

  /// Nom affiché à l'utilisateur.
  String get displayName;

  /// Version actuelle du format des données.
  int get schemaVersion;

  /// Données d'un nouveau bloc.
  Map<String, Object?> createInitialData();

  /// Message d'erreur si les données sont invalides, sinon `null`.
  String? findDataError(Map<String, Object?> data);

  /// Avancement entre 0 et 1, ou `null` si le type n'en mesure pas.
  double? computeProgress(Map<String, Object?> data);
}
