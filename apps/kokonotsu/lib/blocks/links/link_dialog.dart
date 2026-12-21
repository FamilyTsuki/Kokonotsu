import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';
import 'package:material_ui/material_ui.dart';

import 'link_draft.dart';

/// Demande le titre et l'adresse d'un lien. Renvoie `null` si l'utilisateur
/// annule. L'adresse renvoyée est complétée, par exemple avec `https://`.
Future<LinkDraft?> askLink(
  BuildContext context, {
  required String dialogTitle,
  LinkDraft initialDraft = const LinkDraft(title: '', url: ''),
}) {
  Widget buildDialog(BuildContext context) {
    return _LinkDialog(dialogTitle: dialogTitle, initialDraft: initialDraft);
  }

  return showDialog<LinkDraft>(context: context, builder: buildDialog);
}

class _LinkDialog extends StatefulWidget {
  const _LinkDialog({required this.dialogTitle, required this.initialDraft});

  final String dialogTitle;
  final LinkDraft initialDraft;

  @override
  State<_LinkDialog> createState() {
    return _LinkDialogState();
  }
}

class _LinkDialogState extends State<_LinkDialog> {
  late final _titleController = TextEditingController(
    text: widget.initialDraft.title,
  );
  late final _urlController = TextEditingController(
    text: widget.initialDraft.url,
  );
  String? _titleError;
  String? _urlError;

  @override
  void dispose() {
    _titleController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  void _save() {
    final title = _titleController.text.trim();
    final String url;
    try {
      url = normalizeLinkAddress(_urlController.text);
    } on FormatException {
      _showErrors(title: title, urlIsValid: false);
      return;
    }
    if (title.isEmpty) {
      _showErrors(title: title, urlIsValid: true);
      return;
    }
    Navigator.of(context).pop(LinkDraft(title: title, url: url));
  }

  void _showErrors({required String title, required bool urlIsValid}) {
    setState(() {
      _titleError = null;
      _urlError = null;
      if (title.isEmpty) {
        _titleError = 'Donne un titre au lien.';
      }
      if (!urlIsValid) {
        _urlError = 'Adresse invalide.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.dialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Titre',
              errorText: _titleError,
            ),
          ),
          TextField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: 'Adresse',
              hintText: 'github.com/moi/projet',
              errorText: _urlError,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: _cancel, child: const Text('Annuler')),
        FilledButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}

/// Demande confirmation avant de supprimer le lien [linkTitle].
Future<bool> confirmLinkRemoval(BuildContext context, String linkTitle) async {
  Widget buildDialog(BuildContext context) {
    void cancel() {
      Navigator.of(context).pop(false);
    }

    void confirm() {
      Navigator.of(context).pop(true);
    }

    return AlertDialog(
      title: Text('Supprimer le lien « $linkTitle » ?'),
      actions: [
        TextButton(onPressed: cancel, child: const Text('Annuler')),
        FilledButton(onPressed: confirm, child: const Text('Supprimer')),
      ],
    );
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: buildDialog,
  );
  return confirmed == true;
}
