import 'dart:js_interop';

const _newTabTarget = '_blank';

@JS('window.open')
external JSObject? _openWindow(JSString url, JSString target);

/// Ouvre [url] dans un nouvel onglet du navigateur.
void openInBrowserTab(String url) {
  _openWindow(url.toJS, _newTabTarget.toJS);
}
