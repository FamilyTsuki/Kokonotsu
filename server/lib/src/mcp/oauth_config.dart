const mcpOriginVariable = 'KOKONOTSU_MCP_ORIGIN';
const clientId = 'kokonotsu';
const callback = 'https://claude.ai/api/mcp/auth_callback';
const mcpScope = 'mcp';
const resourceMetadataPath = '/.well-known/oauth-protected-resource/mcp';
const authorizationMetadataPath = '/.well-known/oauth-authorization-server';
const authorizePath = '/oauth/authorize';
const tokenPath = '/oauth/token';
const revokePath = '/oauth/revoke';
const mcpPath = '/mcp';

class OAuthConfig {
  OAuthConfig(this.origin) {
    final url = Uri.tryParse(origin);
    if (url == null ||
        url.scheme != 'https' ||
        url.host.isEmpty ||
        url.origin != origin ||
        url.userInfo.isNotEmpty) {
      throw ArgumentError(
        '$mcpOriginVariable doit être une origine HTTPS sans chemin.',
      );
    }
  }

  final String origin;
  String get resource => '$origin$mcpPath';

  Map<String, Object> get resourceMetadata => {
    'resource': resource,
    'resource_name': 'Kokonotsu',
    'authorization_servers': [origin],
    'scopes_supported': [mcpScope],
    'bearer_methods_supported': ['header'],
  };

  Map<String, Object> get authorizationMetadata => {
    'issuer': origin,
    'authorization_endpoint': '$origin$authorizePath',
    'token_endpoint': '$origin$tokenPath',
    'revocation_endpoint': '$origin$revokePath',
    'response_types_supported': ['code'],
    'grant_types_supported': ['authorization_code', 'refresh_token'],
    'code_challenge_methods_supported': ['S256'],
    'token_endpoint_auth_methods_supported': ['none'],
    'revocation_endpoint_auth_methods_supported': ['none'],
    'scopes_supported': [mcpScope],
  };

  bool accepts(Map<String, String> fields) {
    final scope = fields['scope'] ?? mcpScope;
    return fields['client_id'] == clientId &&
        (fields['resource'] ?? resource) == resource &&
        (scope.isEmpty || scope == mcpScope);
  }
}
