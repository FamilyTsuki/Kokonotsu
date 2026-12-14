import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'browser_tab.dart';

const _linkChannel = MethodChannel('kokonotsu/links');
const _openMethod = 'openUrl';
const _urlArgument = 'url';
const _linuxOpenCommand = 'xdg-open';

/// Ouvre une adresse dans l'application prévue pour elle (souvent le
/// navigateur).
abstract interface class LinkOpener {
  Future<void> open(String url);
}

/// Lien impossible à ouvrir.
class LinkOpeningException implements Exception {
  const LinkOpeningException(this.message);

  final String message;

  @override
  String toString() {
    return message;
  }
}

/// Choisit la façon d'ouvrir un lien selon la plateforme : nouvel onglet sur
/// le web, code Android de l'app, `xdg-open` sur Linux.
class SystemLinkOpener implements LinkOpener {
  const SystemLinkOpener();

  @override
  Future<void> open(String url) async {
    if (kIsWeb) {
      openInBrowserTab(url);
      return;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _openOnAndroid(url);
      return;
    }
    await _openWithXdgOpen(url);
  }

  Future<void> _openOnAndroid(String url) async {
    try {
      await _linkChannel.invokeMethod<void>(_openMethod, {_urlArgument: url});
    } on PlatformException catch (error) {
      throw LinkOpeningException('No app can open $url: ${error.message}');
    }
  }

  Future<void> _openWithXdgOpen(String url) async {
    final ProcessResult result;
    try {
      result = await Process.run(_linuxOpenCommand, [url]);
    } on ProcessException catch (error) {
      throw LinkOpeningException(
        '$_linuxOpenCommand is not available: ${error.message}',
      );
    }
    if (result.exitCode != 0) {
      throw LinkOpeningException(
        '$_linuxOpenCommand failed (${result.exitCode}): ${result.stderr}',
      );
    }
  }
}
