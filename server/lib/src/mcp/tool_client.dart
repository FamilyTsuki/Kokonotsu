import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';

const _toolRoutes = {'projects', 'blocks', 'notes', 'sync', 'notifications'};

/// Adaptateur interne limité aux routes utilisées par les outils autorisés.
class ToolClient extends http.BaseClient {
  ToolClient(this._routes);

  final Handler _routes;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = request.url.pathSegments;
    if (path.isEmpty || !_toolRoutes.contains(path.first)) {
      throw http.ClientException('Route indisponible pour les outils.');
    }
    final response = await _routes(
      Request(
        request.method,
        request.url,
        headers: request.headers,
        body: request.finalize(),
      ),
    );
    return http.StreamedResponse(
      response.read(),
      response.statusCode,
      headers: response.headers,
    );
  }
}
