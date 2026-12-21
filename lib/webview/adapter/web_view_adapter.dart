import 'dart:async';

/// Receives raw arguments sent by the page through the native bridge.
typedef WebViewBridgeMessageHandler = FutureOr<void> Function(
  List<dynamic> args,
);

/// Platform-independent operations needed by the Bilibili bridge.
///
/// This intentionally covers only the WebView subset used by the bridge:
/// executing script, loading a URL, reading the current URL and disposal.
abstract interface class WebViewAdapter {
  set messageHandler(WebViewBridgeMessageHandler? handler);

  Future<void> evaluateJavascript(String source);

  Future<void> loadUrl(String url);

  Future<Uri?> getCurrentUrl();

  void dispose();
}
