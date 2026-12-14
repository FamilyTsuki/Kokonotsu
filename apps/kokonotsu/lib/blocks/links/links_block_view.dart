import 'package:flutter/services.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:material_ui/material_ui.dart';

import 'link_dialog.dart';
import 'link_draft.dart';
import 'link_opener.dart';
import 'link_tile.dart';

/// Contenu d'un bloc liens : les liens du projet, ouverts d'un appui, et
/// bouton pour en ajouter un.
class LinksBlockView extends StatelessWidget {
  const LinksBlockView({
    super.key,
    required this.block,
    required this.onDataChanged,
    this.linkOpener = const SystemLinkOpener(),
  });

  final Block block;
  final Future<void> Function(Map<String, Object?> data) onDataChanged;
  final LinkOpener linkOpener;

  LinkList get _links {
    return LinkList.fromData(block.data);
  }

  Future<void> _addLink(BuildContext context) async {
    final draft = await askLink(context, dialogTitle: 'Nouveau lien');
    if (draft == null) {
      return;
    }
    final updatedLinks = _links.withNewLink(title: draft.title, url: draft.url);
    await onDataChanged(updatedLinks.toData());
  }

  Future<void> _openLink(BuildContext context, Link link) async {
    try {
      await linkOpener.open(link.url);
    } on LinkOpeningException catch (error) {
      if (!context.mounted) {
        return;
      }
      _showMessage(context, 'Impossible d\'ouvrir le lien : $error');
    }
  }

  Future<void> _copyLink(BuildContext context, Link link) async {
    await Clipboard.setData(ClipboardData(text: link.url));
    if (!context.mounted) {
      return;
    }
    _showMessage(context, 'Adresse copiée.');
  }

  Future<void> _editLink(BuildContext context, Link link) async {
    final draft = await askLink(
      context,
      dialogTitle: 'Modifier le lien',
      initialDraft: LinkDraft(title: link.title, url: link.url),
    );
    if (draft == null) {
      return;
    }
    final updatedLinks = _links.withLinkChanged(
      link.id,
      title: draft.title,
      url: draft.url,
    );
    await onDataChanged(updatedLinks.toData());
  }

  Future<void> _removeLink(BuildContext context, Link link) async {
    final confirmed = await confirmLinkRemoval(context, link.title);
    if (!confirmed) {
      return;
    }
    await onDataChanged(_links.withoutLink(link.id).toData());
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    void addLink() {
      _addLink(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._buildLinkTiles(context),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: addLink,
            icon: const Icon(Icons.add_link),
            label: const Text('Ajouter un lien'),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildLinkTiles(BuildContext context) {
    final tiles = <Widget>[];
    for (final link in _links.links) {
      void openLink() {
        _openLink(context, link);
      }

      void handleAction(LinkAction action) {
        _handleAction(context, link, action);
      }

      tiles.add(LinkTile(link: link, onOpen: openLink, onAction: handleAction));
    }
    return tiles;
  }

  void _handleAction(BuildContext context, Link link, LinkAction action) {
    switch (action) {
      case LinkAction.copy:
        _copyLink(context, link);
      case LinkAction.edit:
        _editLink(context, link);
      case LinkAction.remove:
        _removeLink(context, link);
    }
  }
}
