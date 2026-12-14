import 'package:material_ui/material_ui.dart';

/// Demande un texte d'une ligne. Renvoie le texte sans espaces autour, ou
/// `null` si l'utilisateur annule.
Future<String?> askText(
  BuildContext context, {
  required String dialogTitle,
  required String fieldLabel,
  required String confirmLabel,
}) {
  Widget buildDialog(BuildContext context) {
    return _TextDialog(
      dialogTitle: dialogTitle,
      fieldLabel: fieldLabel,
      confirmLabel: confirmLabel,
    );
  }

  return showDialog<String>(context: context, builder: buildDialog);
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.dialogTitle,
    required this.fieldLabel,
    required this.confirmLabel,
  });

  final String dialogTitle;
  final String fieldLabel;
  final String confirmLabel;

  @override
  State<_TextDialog> createState() {
    return _TextDialogState();
  }
}

class _TextDialogState extends State<_TextDialog> {
  final _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  void _confirm() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      return;
    }
    Navigator.of(context).pop(text);
  }

  void _confirmFromKeyboard(String text) {
    _confirm();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.dialogTitle),
      content: TextField(
        controller: _textController,
        autofocus: true,
        decoration: InputDecoration(labelText: widget.fieldLabel),
        onSubmitted: _confirmFromKeyboard,
      ),
      actions: [
        TextButton(onPressed: _cancel, child: const Text('Annuler')),
        FilledButton(onPressed: _confirm, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
