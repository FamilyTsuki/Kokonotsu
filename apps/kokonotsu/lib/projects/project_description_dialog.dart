import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

const _fieldMinLines = 3;
const _fieldMaxLines = 8;

/// Demande la description d'un projet, préremplie avec [initialDescription].
/// Un texte vide efface la description. Renvoie `null` si l'utilisateur
/// annule.
Future<String?> askProjectDescription(
  BuildContext context, {
  required String initialDescription,
}) {
  Widget buildDialog(BuildContext context) {
    return _DescriptionDialog(initialDescription: initialDescription);
  }

  return showDialog<String>(context: context, builder: buildDialog);
}

class _DescriptionDialog extends StatefulWidget {
  const _DescriptionDialog({required this.initialDescription});

  final String initialDescription;

  @override
  State<_DescriptionDialog> createState() {
    return _DescriptionDialogState();
  }
}

class _DescriptionDialogState extends State<_DescriptionDialog> {
  late final _textController = TextEditingController(
    text: widget.initialDescription,
  );

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  void _save() {
    Navigator.of(context).pop(_textController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Description du projet'),
      content: TextField(
        controller: _textController,
        autofocus: true,
        minLines: _fieldMinLines,
        maxLines: _fieldMaxLines,
        maxLength: maxProjectDescriptionLength,
        keyboardType: TextInputType.multiline,
        decoration: const InputDecoration(
          hintText: 'Ce qu\'est le projet, son but…',
        ),
      ),
      actions: [
        TextButton(onPressed: _cancel, child: const Text('Annuler')),
        FilledButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}
