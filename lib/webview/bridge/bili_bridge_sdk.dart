import 'dart:convert';

/// Builds the JavaScript shim injected at document start.
///
/// The shim creates the official bridge transport objects (`window.biliInject`
/// and `window.biliInjectV2`) and queues messages until the native channel is
/// available. It supports both transports used by PiliNara's WebViews:
///
/// * `flutter_inappwebview` via `callHandler`
/// * Linux WebKitGTK via a JavaScript channel
String buildBiliBridgeSdk({
  required String handlerName,
  required String linuxChannelName,
}) {
  final inAppHandler = jsonEncode(handlerName);
  final linuxChannel = jsonEncode(linuxChannelName);
  return '''
(function() {
  if (window.biliInject && window.biliInjectV2) return;
  var queue = [];
  var retryScheduled = false;
  function send(item) {
    var bridge = window.flutter_inappwebview;
    if (bridge && typeof bridge.callHandler === 'function') {
      try {
        bridge.callHandler($inAppHandler, item.message, item.version);
        return true;
      } catch (e) {}
    }
    var channel = window[$linuxChannel];
    if (channel && typeof channel.postMessage === 'function') {
      try {
        channel.postMessage(JSON.stringify({
          message: item.message,
          version: item.version
        }));
        return true;
      } catch (e) {}
    }
    return false;
  }
  function flush() {
    while (queue.length) {
      if (!send(queue[0])) {
        if (!retryScheduled) {
          retryScheduled = true;
          setTimeout(function() {
            retryScheduled = false;
            flush();
          }, 50);
        }
        return;
      }
      queue.shift();
    }
  }
  function post(message, version) {
    queue.push({
      message: typeof message === 'string' ? message : JSON.stringify(message),
      version: version
    });
    flush();
  }
  if (!window.biliInject) {
    window.biliInject = {postMessage: function(message) { post(message, 1); }};
  }
  if (!window.biliInjectV2) {
    window.biliInjectV2 = {postMessage: function(message) { post(message, 2); }};
  }
})();
''';
}
