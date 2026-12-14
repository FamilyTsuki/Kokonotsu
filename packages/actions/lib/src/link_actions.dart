import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';

import 'action_exception.dart';
import 'links_block_lookup.dart';
import 'project_actions.dart';
import 'project_details.dart';
import 'project_lookup.dart';

/// Ajout et suppression des liens d'un projet.
extension LinkActions on ProjectActions {
  /// Ajoute un lien, en créant le bloc liens si le projet n'en a pas.
  /// L'adresse est complétée, par exemple avec `https://`.
  Future<LinkChange> addLink(
    String projectReference,
    String title,
    String address,
  ) async {
    final url = _normalizeAddress(address);
    final project = await findProject(apiClient, projectReference);
    final linksBlock = await _findOrAddLinksBlock(project);

    final updatedList = LinkList.fromData(linksBlock.data)
        .withNewLink(title: title, url: url);
    await apiClient.updateBlockData(linksBlock.id, updatedList.toData());
    return LinkChange(project: project, link: updatedList.links.last);
  }

  /// Supprime le lien [linkId] et le renvoie.
  Future<LinkChange> removeLink(String projectReference, String linkId) async {
    final project = await findProject(apiClient, projectReference);
    final blocks = await apiClient.listBlocks(project.id);
    final linksBlock = findLinksBlock(blocks);
    if (linksBlock == null) {
      throw ActionException('${project.name} n\'a pas de liens.');
    }

    final linkList = LinkList.fromData(linksBlock.data);
    final removedLink = linkList.findLink(linkId);
    if (removedLink == null) {
      throw ActionException('Aucun lien $linkId dans ${project.name}.');
    }
    await apiClient.updateBlockData(
      linksBlock.id,
      linkList.withoutLink(linkId).toData(),
    );
    return LinkChange(project: project, link: removedLink);
  }

  String _normalizeAddress(String address) {
    try {
      return normalizeLinkAddress(address);
    } on FormatException catch (error) {
      throw ActionException('Adresse invalide : ${error.message}');
    }
  }

  Future<Block> _findOrAddLinksBlock(Project project) async {
    final blocks = await apiClient.listBlocks(project.id);
    final existingBlock = findLinksBlock(blocks);
    if (existingBlock != null) {
      return existingBlock;
    }
    return apiClient.addBlock(project.id, const LinksBlockType().id);
  }
}
