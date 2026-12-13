const _idField = 'id';
const _nameField = 'name';
const _createdAtField = 'created_at';

/// Usage d'un token : une session de l'app ou un accès pour un script.
enum AccessTokenKind { session, api }

/// Token d'accès. Seul le hash du secret est conservé.
class AccessToken {
  const AccessToken({
    required this.id,
    required this.kind,
    required this.name,
    required this.secretHash,
    required this.createdAt,
    this.revokedAt,
  });

  final String id;
  final AccessTokenKind kind;
  final String name;
  final String secretHash;
  final DateTime createdAt;
  final DateTime? revokedAt;

  bool get isRevoked {
    return revokedAt != null;
  }

  AccessToken revoke(DateTime revokedAt) {
    return AccessToken(
      id: id,
      kind: kind,
      name: name,
      secretHash: secretHash,
      createdAt: createdAt,
      revokedAt: revokedAt,
    );
  }

  /// Données affichables, sans le hash du secret.
  Map<String, Object?> toPublicJson() {
    return {
      _idField: id,
      _nameField: name,
      _createdAtField: createdAt.toIso8601String(),
    };
  }
}
