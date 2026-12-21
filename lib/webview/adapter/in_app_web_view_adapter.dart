import 'dart:async';

import 'package:PiliPlus/webview/adapter/web_view_adapter.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Adapter for `flutter_inappwebview` platforms
/// (Android, iOS, macOS and Windows/WebView2).
class InAppWebViewAdapter implements WebViewAdapter {
  InAppWebViewAdapter({required this.handlerName});

  final String handlerName;

  InAppWebViewController? _controller;
  bool _disposed = false;

  @override
  WebViewBridgeMessageHandler? messageHandler;

  void attach(InAppWebViewController controller) {
    if (_disposed) return;
    _controller = controller;
    controller.addJavaScriptHandler(
      handlerName: handlerName,
      callback: (args) {
        final handler = messageHandler;
        if (!_disposed && handler != null) {
          unawaited(Future.sync(() => handler(args)));
        }
        return null;
      },
    );
  }

  @override
  Future<void> evaluateJavascript(String source) async {
    final controller = _controller;
    if (_disposed || controller == null) return;
    await controller.evaluateJavascript(source: source);
  }

  @override
  Future<void> loadUrl(String url) async {
    final controller = _controller;
    if (_disposed || controller == null) {
      throw StateError('WebView is not ready');
    }
    await controller.loadUrl(urlRequest: URLRequest(url: WebUri(url)));
  }

  @override
  Future<Uri?> getCurrentUrl() async {
    final controller = _controller;
    if (_disposed || controller == null) return null;
    final url = await controller.getUrl();
    return url == null ? null : Uri.tryParse(url.toString());
  }

  @override
  void dispose() {
    _disposed = true;
    _controller = null;
    messageHandler = null;
  }
}
