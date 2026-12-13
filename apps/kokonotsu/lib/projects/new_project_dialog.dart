import 'package:material_ui/material_ui.dart';

/// Demande le nom d'un nouveau projet. Renvoie `null` si l'utilisateur annule.
Future<String?> askNewProjectName(BuildContext context) {
  return showDialog<String>(context: context, builder: _buildDialog);
}

Widget _buildDialog(BuildContext context) {
  return const _NewProjectDialog();
}

class _NewProjectDialog extends StatefulWidget {
  const _NewProjectDialog();

  @override
  State<_NewProjectDialog> createState() {
    return _NewProjectDialogState();
  }
}

class _NewProjectDialogState extends State<_NewProjectDialog> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _cancel() {
    Navigator.of(context).pop();
  }

  void _confirm() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(name);
  }

  void _confirmFromKeyboard(String name) {
    _confirm();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nouveau projet'),
      content: TextField(
        controller: _nameController,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Nom'),
        onSubmitted: _confirmFromKeyboard,
      ),
      actions: [
        TextButton(onPressed: _cancel, child: const Text('Annuler')),
        FilledButton(onPressed: _confirm, child: const Text('Créer')),
      ],
    );
  }
}
