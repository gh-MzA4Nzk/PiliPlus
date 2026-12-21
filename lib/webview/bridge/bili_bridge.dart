import 'dart:async';
import 'dart:convert';

import 'package:PiliPlus/webview/adapter/web_view_adapter.dart';
import 'package:PiliPlus/webview/bridge/bili_bridge_registry.dart';
import 'package:PiliPlus/webview/bridge/bili_bridge_sdk.dart';

/// Protocol/core layer of the Bilibili JSBridge.
///
/// It understands the v1/v2 callback conventions and dispatches methods to a
/// [BiliBridgeRegistry]. Platform and WebView details stay behind
/// [WebViewAdapter]; capability implementations stay in the registry.
class BiliBridge {
  BiliBridge({required this.adapter, required this.registry});

  /// JS handler name registered on `flutter_inappwebview` platforms.
  static const String handlerName = 'biliBridge';

  /// JavaScript channel name used on Linux (WebKitGTK).
  static const String linuxChannelName = '__piliNativeBridge';

  static String get shimScript => buildBiliBridgeSdk(
    handlerName: handlerName,
    linuxChannelName: linuxChannelName,
  );

  /// Whether the bridge may answer messages from this URL.
  static bool supportsUrl(Uri uri) {
    if (uri.scheme != 'https') return false;
    final host = uri.host.toLowerCase();
    return host != 'passport.bilibili.com' &&
        (host == 'bilibili.com' || host.endsWith('.bilibili.com'));
  }

  final WebViewAdapter adapter;
  final BiliBridgeRegistry registry;
  bool _disposed = false;

  Future<void> handleMessage(List<dynamic> args) async {
    if (_disposed || args.isEmpty) return;
    final raw = args.first;
    final version = args.length > 1 && args[1] == 1 ? 1 : 2;
    final Object? decoded;
    if (raw is String) {
      try {
        decoded = jsonDecode(raw);
      } catch (_) {
        return;
      }
    } else {
      decoded = raw;
    }
    if (decoded is! Map || decoded['method'] is! String) return;

    // Do not expose the bridge to pages outside the allowed main-frame origin.
    final Uri? currentUrl;
    try {
      currentUrl = await adapter.getCurrentUrl();
    } catch (_) {
      return;
    }
    if (_disposed || currentUrl == null || !supportsUrl(currentUrl)) return;

    final method = decoded['method'] as String;
    final rawData = decoded['data'];
    Map<String, dynamic>? data;
    Object? callbackId = decoded['callbackId'];
    if (rawData is String) {
      // Non-Android v1 bridges serialize `data` as a JSON string.
      try {
        final parsed = jsonDecode(rawData);
        if (parsed is Map) {
          data = Map<String, dynamic>.from(parsed);
        }
      } catch (_) {}
    } else if (rawData is Map) {
      data = Map<String, dynamic>.from(rawData);
    }
    if (version == 1 && data != null) {
      // v1 carries the callback id inside data; v2 puts it at the top level.
      final nestedCallbackId = data.remove('callbackId');
      callbackId ??= nestedCallbackId;
    }

    Object? response;
    if (method == 'global.getAllSupport') {
      final methods = registry.methods.toList();
      response = version == 1
          ? methods
          : {
              'code': 0,
              'data': {'methods': methods},
            };
    } else {
      final handler = registry.handlerFor(method);
      if (handler != null) {
        try {
          final result = await handler(data ?? <String, dynamic>{});
          response = version == 1 ? result : {'code': 0, 'data': result};
        } catch (e) {
          response = {'code': -1, 'msg': e.toString()};
        }
      } else {
        response = {'code': -1, 'msg': 'unsupported method: $method'};
      }
    }

    if (callbackId is num && !_disposed) {
      await _sendCallback(version, callbackId, response);
    }
  }

  Future<void> _sendCallback(
    int version,
    num callbackId,
    Object? response,
  ) async {
    final bridge = version == 1 ? 'biliInject' : 'biliInjectV2';
    try {
      await adapter.evaluateJavascript(
        'window.$bridge && window.$bridge.biliCallbackReceived && '
        'window.$bridge.biliCallbackReceived(${jsonEncode(callbackId)}, '
        '${jsonEncode(response)});',
      );
    } catch (_) {
      // The page may have navigated away before the callback was sent.
    }
  }

  void dispose() {
    _disposed = true;
  }
}
