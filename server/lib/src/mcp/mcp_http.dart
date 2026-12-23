import 'dart:convert';
import 'dart:io';

import 'package:kokonotsu_mcp/kokonotsu_mcp.dart';
import 'package:shelf/shelf.dart';

import '../auth/password_check.dart';
import '../json_http.dart';
import 'consent.dart';
import 'oauth_config.dart';
import 'oauth_grants.dart';
import 'tool_client.dart';

const _maxFormBytes = 16384;
const _maxRpcBytes = 1048576;
const _formType = 'application/x-www-form-urlencoded';
const _privateHeaders = {
  'cache-control': 'no-store',
  'referrer-policy': 'same-origin',
  'x-content-type-options': 'nosniff',
};

Handler withRemoteMcp({
  required String? origin,
  required PasswordCheck password,
  required Handler routes,
  required Handler rest,
  required DateTime Function() now,
}) {
  if (origin == null || origin.isEmpty) {
    return rest;
  }
  final config = OAuthConfig(origin);
  final grants = OAuthGrants(now);
  final consent = Consent(config, password, grants);
  final rpc = McpRpc(ToolClient(routes), Uri.parse(origin));
  final remote = _Remote(config, grants, consent, rpc);
  return (Request request) async {
    final path = request.requestedUri.path;
    if (!remote.paths.contains(path)) {
      return rest(request);
    }
    try {
      final response = await remote.handle(request, path);
      return response.change(headers: _privateHeaders);
    } on FormatException {
      return Response(400, headers: _privateHeaders);
    } on _TooLarge {
      return Response(413, headers: _privateHeaders);
    } on Object catch (error, stack) {
      stderr.writeln('MCP $path: ${error.runtimeType}\n$stack');
      return Response.internalServerError(headers: _privateHeaders);
    }
  };
}

class _Remote {
  _Remote(this.config, this.grants, this.consent, this.rpc);

  final OAuthConfig config;
  final OAuthGrants grants;
  final Consent consent;
  final McpRpc rpc;
  final paths = const {
    mcpPath,
    resourceMetadataPath,
    '/.well-known/oauth-protected-resource',
    authorizationMetadataPath,
    authorizePath,
    tokenPath,
    revokePath,
  };

  Future<Response> handle(Request request, String path) async {
    if (path == mcpPath) {
      return _mcp(request);
    }
    if (request.method == 'GET') {
      switch (path) {
        case authorizationMetadataPath:
          return jsonResponse(200, config.authorizationMetadata);
        case resourceMetadataPath:
        case '/.well-known/oauth-protected-resource':
          return jsonResponse(200, config.resourceMetadata);
        case authorizePath:
          return consent.show(request);
      }
    }
    if (request.method != 'POST' ||
        !const {authorizePath, tokenPath, revokePath}.contains(path)) {
      return Response(405);
    }
    if (request.mimeType != _formType) {
      return Response(415);
    }
    final raw = await _body(request, _maxFormBytes);
    final fields = Uri.splitQueryString(raw);
    if (fields.length != raw.split('&').length) {
      return jsonResponse(400, {'error': 'invalid_request'});
    }
    if (path == authorizePath) {
      return consent.submit(request, fields);
    }
    if (!config.accepts(fields)) {
      return jsonResponse(400, {'error': 'invalid_request'});
    }
    if (path == revokePath) {
      await grants.revoke(fields['token'] ?? '');
      return Response(200);
    }
    final tokens = await grants.exchange(fields);
    if (tokens == null) {
      return jsonResponse(400, {'error': 'invalid_grant'});
    }
    return jsonResponse(200, tokens);
  }

  Future<Response> _mcp(Request request) async {
    final origin = request.headers['origin'];
    if (origin != null &&
        origin != config.origin &&
        origin != Uri.parse(callback).origin) {
      return Response.forbidden('Origine refusée.');
    }
    if (!await grants.allows(request.headers['authorization'])) {
      return Response(
        401,
        headers: {
          'www-authenticate':
              'Bearer resource_metadata="${config.origin}$resourceMetadataPath", scope="$mcpScope"',
        },
      );
    }
    if (request.method != 'POST') {
      return Response(405, headers: {'allow': 'POST'});
    }
    if (request.mimeType != 'application/json') {
      return Response(415);
    }
    final version = request.headers['mcp-protocol-version'];
    if (version != null && !mcpVersions.contains(version)) {
      return Response.badRequest(body: 'Version MCP non prise en charge.');
    }
    final message = jsonDecode(await _body(request, _maxRpcBytes));
    if (message is! JsonObject) {
      return Response(400);
    }
    final result = await rpc.handle(message);
    if (result == null) {
      return Response(202);
    }
    return jsonResponse(200, result);
  }
}

class _TooLarge implements Exception {}

Future<String> _body(Request request, int limit) async {
  final bytes = <int>[];
  await for (final chunk in request.read()) {
    if (bytes.length + chunk.length > limit) {
      throw _TooLarge();
    }
    bytes.addAll(chunk);
  }
  return utf8.decode(bytes);
}
