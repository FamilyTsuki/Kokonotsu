import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:material_ui/material_ui.dart';

enum LinkAction { copy, edit, remove }

/// Un lien : titre, adresse et menu d'options. Un appui ouvre le lien.
class LinkTile extends StatelessWidget {
  const LinkTile({
    super.key,
    required this.link,
    required this.onOpen,
    required this.onAction,
  });

  final Link link;
  final VoidCallback onOpen;
  final void Function(LinkAction action) onAction;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.link),
      title: Text(link.title),
      subtitle: Text(
        link.url,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      onTap: onOpen,
      trailing: PopupMenuButton<LinkAction>(
        tooltip: 'Options du lien',
        onSelected: onAction,
        itemBuilder: _buildMenuItems,
      ),
    );
  }

  List<PopupMenuEntry<LinkAction>> _buildMenuItems(BuildContext context) {
    return const [
      PopupMenuItem(value: LinkAction.copy, child: Text("Copier l'adresse")),
      PopupMenuItem(value: LinkAction.edit, child: Text('Modifier')),
      PopupMenuItem(value: LinkAction.remove, child: Text('Supprimer')),
    ];
  }
}
