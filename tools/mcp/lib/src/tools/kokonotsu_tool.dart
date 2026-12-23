import 'dart:convert';

import 'package:dart_mcp/server.dart';
import 'package:http/http.dart' as http;
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_client/kokonotsu_client.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';

/// Ce que fait un outil : à partir des arguments, un résultat à encoder en JSON.
typedef ToolAction = Future<Object?> Function(ToolArguments arguments);

/// Argument manquant ou mal formé.
class ToolArgumentException implements Exception {
  const ToolArgumentException(this.message);

  final String message;
}

/// Arguments reçus par un outil.
class ToolArguments {
  const ToolArguments(this._values);

  final Map<String, Object?> _values;

  void checkKeys(Set<String> allowed) {
    for (final key in _values.keys) {
      if (!allowed.contains(key)) {
        throw ToolArgumentException('Champ inconnu « $key ».');
      }
    }
  }

  bool readFlag(String name) {
    if (!_values.containsKey(name)) {
      return false;
    }
    final value = _values[name];
    if (value is! bool) {
      throw ToolArgumentException('Argument "$name" doit être un booléen.');
    }
    return value;
  }

  List<ToolArguments> readObjects(String name) {
    if (!_values.containsKey(name)) {
      return const [];
    }
    final values = _values[name];
    if (values is! List) {
      throw ToolArgumentException('Argument "$name" doit être une liste.');
    }
    final items = <ToolArguments>[];
    for (final value in values) {
      if (value is! Map<String, Object?>) {
        throw ToolArgumentException('Objet attendu dans "$name".');
      }
      items.add(ToolArguments(value));
    }
    return items;
  }

  String readString(String name) {
    final value = _values[name];
    if (value is! String || value.isEmpty) {
      throw ToolArgumentException('Argument "$name" manquant.');
    }
    return value;
  }

  /// Argument texte facultatif, ou `null` s'il est absent ou vide.
  String? readOptionalString(String name) {
    final value = _values[name];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw ToolArgumentException('Argument "$name" doit être un texte.');
    }
    if (value.isEmpty) {
      return null;
    }
    return value;
  }

  /// Entier positif facultatif, ou `null` s'il est absent.
  int? readOptionalPositiveInt(String name) {
    final value = _values[name];
    if (value == null) {
      return null;
    }
    if (value is! int || value < 1) {
      throw ToolArgumentException(
        'Argument "$name" doit être un entier positif.',
      );
    }
    return value;
  }

  /// Date `AAAA-MM-JJ` facultative, ou `null` si elle est absente ou vide.
  DueDate? readOptionalDueDate(String name) {
    final text = readOptionalString(name);
    if (text == null) {
      return null;
    }
    try {
      return DueDate.parse(text);
    } on FormatException {
      throw ToolArgumentException(
        'Argument "$name" doit être une date comme 2026-12-31.',
      );
    }
  }
}

/// Un outil MCP : sa description pour l'IA et l'action qu'il lance.
class KokonotsuTool {
  const KokonotsuTool({required this.definition, required this.action});

  final Tool definition;
  final ToolAction action;

  /// Lance l'action et renvoie son résultat en JSON, ou l'erreur en texte.
  Future<CallToolResult> call(CallToolRequest request) async {
    var values = <String, Object?>{};
    final receivedValues = request.arguments;
    if (receivedValues != null) {
      values = receivedValues;
    }

    try {
      final result = await action(ToolArguments(values));
      return CallToolResult(content: [TextContent(text: jsonEncode(result))]);
    } on ToolArgumentException catch (error) {
      return _errorResult(error.message);
    } on ActionException catch (error) {
      return _errorResult(error.message);
    } on ApiException catch (error) {
      return _errorResult('Erreur du serveur : ${error.message}');
    } on http.ClientException catch (error) {
      return _errorResult('Serveur injoignable : ${error.message}');
    }
  }

  CallToolResult _errorResult(String message) {
    return CallToolResult(content: [TextContent(text: message)], isError: true);
  }
}
