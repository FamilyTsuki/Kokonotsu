import 'package:http/http.dart' as http;
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api_error_message.dart';
import '../forest/forest_sheet.dart';
import 'session.dart';

const _formMaxWidth = 360.0;
const _spacing = 16.0;

/// Écran de connexion : l'adresse du serveur et son mot de passe.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.session});

  final Session session;

  @override
  State<LoginScreen> createState() {
    return _LoginScreenState();
  }
}

class _LoginScreenState extends State<LoginScreen> {
  late final _serverAddressController = TextEditingController(
    text: widget.session.serverAddress,
  );
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _serverAddressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(_startSubmitting);

    String? errorMessage;
    try {
      await widget.session.login(
        serverAddress: _serverAddressController.text,
        password: _passwordController.text,
      );
    } on FormatException catch (error) {
      errorMessage = error.message;
    } on ApiException catch (error) {
      errorMessage = error.message;
    } on http.ClientException {
      errorMessage = unreachableServerMessage;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _isSubmitting = false;
      _errorMessage = errorMessage;
    });
  }

  void _startSubmitting() {
    _isSubmitting = true;
    _errorMessage = null;
  }

  void _submitFromKeyboard(String password) {
    _submit();
  }

  VoidCallback? _submitAction() {
    if (_isSubmitting) {
      return null;
    }
    return _submit;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _formMaxWidth),
          child: Padding(
            padding: const EdgeInsets.all(_spacing),
            child: ForestSheet(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _buildFormChildren(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFormChildren(BuildContext context) {
    final children = <Widget>[
      Text(
        'Kokonotsu',
        style: Theme.of(context).textTheme.headlineMedium,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: _spacing),
      TextField(
        controller: _serverAddressController,
        keyboardType: TextInputType.url,
        autocorrect: false,
        decoration: const InputDecoration(
          labelText: 'Adresse du serveur',
          hintText: 'https://koko.example.org',
        ),
      ),
      const SizedBox(height: _spacing),
      TextField(
        controller: _passwordController,
        obscureText: true,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Mot de passe'),
        onSubmitted: _submitFromKeyboard,
      ),
      const SizedBox(height: _spacing),
      FilledButton(
        onPressed: _submitAction(),
        child: const Text('Se connecter'),
      ),
    ];

    final errorMessage = _errorMessage;
    if (errorMessage != null) {
      children.add(const SizedBox(height: _spacing));
      children.add(
        Text(
          errorMessage,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
          textAlign: TextAlign.center,
        ),
      );
    }
    return children;
  }
}
