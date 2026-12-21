import 'dart:async';
import 'dart:convert';

import 'package:PiliPlus/webview/adapter/web_view_adapter.dart';
import 'package:webview_all_linux/webview_all_linux.dart';
import 'package:webview_platform_interface/webview_platform_interface.dart'
    show JavaScriptChannelParams, LoadRequestParams;

/// Adapter for the Linux WebKitGTK implementation (`webview_all_linux`).
///
/// The page sends messages through a JavaScript channel registered before the
/// first navigation. Every message is a JSON envelope containing both the
/// original JSON payload and its JSBridge protocol version.
class LinuxWebViewAdapter implements WebViewAdapter {
  LinuxWebViewAdapter({required this.channelName});

  final String channelName;

  LinuxWebViewController? _controller;
  bool _disposed = false;

  @override
  WebViewBridgeMessageHandler? messageHandler;

  /// Channel to register before loading the page.
  late final JavaScriptChannelParams channel = JavaScriptChannelParams(
    name: channelName,
    onMessageReceived: (message) {
      if (_disposed) return;
      try {
        final decoded = jsonDecode(message.message);
        if (decoded is! Map) return;
        final raw = decoded['message'];
        final version = decoded['version'];
        if (raw is String && version is num) {
          final handler = messageHandler;
          if (handler != null) {
            unawaited(Future.sync(() => handler([raw, version.toInt()])));
          }
        }
      } catch (_) {
        // The channel is private to this bridge; ignore foreign messages.
      }
    },
  );

  void attach(LinuxWebViewController controller) {
    if (_disposed) return;
    _controller = controller;
  }

  @override
  Future<void> evaluateJavascript(String source) async {
    final controller = _controller;
    if (_disposed || controller == null) return;
    await controller.runJavaScript(source);
  }

  @override
  Future<void> loadUrl(String url) async {
    final controller = _controller;
    if (_disposed || controller == null) {
      throw StateError('WebView is not ready');
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      throw ArgumentError.value(url, 'url', 'invalid url');
    }
    await controller.loadRequest(LoadRequestParams(uri: uri));
  }

  @override
  Future<Uri?> getCurrentUrl() async {
    final controller = _controller;
    if (_disposed || controller == null) return null;
    final url = await controller.currentUrl();
    return url == null ? null : Uri.tryParse(url);
  }

  @override
  void dispose() {
    _disposed = true;
    _controller = null;
    messageHandler = null;
  }
}
