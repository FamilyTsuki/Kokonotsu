import 'dart:io';

import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../../json_http.dart';
import '../../progress/project_blocks.dart';
import '../../progress/request_errors.dart';
import '../../progress/request_fields.dart';
import 'link_json.dart';

const _titleField = 'title';
const _urlField = 'url';
const _linksType = LinksBlockType();

/// Liens d'un projet, rangés dans son premier bloc liens.
class LinkRoutes {
  LinkRoutes(this.projectBlocks);

  final ProjectBlocks projectBlocks;

  void register(Router router) {
    router.get('/projects/<projectId>/links', _listLinks);
    router.post('/projects/<projectId>/links', _addLink);
    router.delete('/projects/<projectId>/links/<linkId>', _deleteLink);
  }

  Future<Response> _listLinks(Request request, String projectId) {
    Future<Response> handle() async {
      final linksJson = <Map<String, Object?>>[];
      for (final link in (await _readLinkList(projectId)).links) {
        linksJson.add(linkJson(link));
      }
      return jsonResponse(HttpStatus.ok, {'links': linksJson});
    }

    return respondWithErrors(handle);
  }

  Future<Response> _addLink(Request request, String projectId) {
    Future<Response> handle() async {
      await projectBlocks.requireProject(projectId);
      final body = await readRequestObject(request);
      final title = readRequiredText(body, _titleField);
      final url = _readAddress(body);

      final block = await projectBlocks.findOrAddBlock(projectId, _linksType);
      final updatedList = LinkList.fromData(block.data)
          .withNewLink(title: title, url: url);
      await projectBlocks.saveData(block, updatedList.toData());

      final newLink = updatedList.links.last;
      return createdResponse(
        '/projects/$projectId/links/${newLink.id}',
        linkJson(newLink),
      );
    }

    return respondWithErrors(handle);
  }

  Future<Response> _deleteLink(
    Request request,
    String projectId,
    String linkId,
  ) {
    Future<Response> handle() async {
      final block = await projectBlocks.findBlockOfType(
        projectId,
        _linksType.id,
      );
      if (block == null) {
        throw ResourceNotFoundException('Link "$linkId" does not exist.');
      }
      final links = LinkList.fromData(block.data);
      if (links.findLink(linkId) == null) {
        throw ResourceNotFoundException('Link "$linkId" does not exist.');
      }
      await projectBlocks.saveData(block, links.withoutLink(linkId).toData());
      return Response(HttpStatus.noContent);
    }

    return respondWithErrors(handle);
  }

  String _readAddress(Map<String, Object?> body) {
    final text = readRequiredText(body, _urlField);
    try {
      return normalizeLinkAddress(text);
    } on FormatException catch (error) {
      throw InvalidRequestException(error.message);
    }
  }

  Future<LinkList> _readLinkList(String projectId) async {
    final block = await projectBlocks.findBlockOfType(projectId, _linksType.id);
    if (block == null) {
      return const LinkList([]);
    }
    return LinkList.fromData(block.data);
  }
}
