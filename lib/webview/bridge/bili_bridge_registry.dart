import 'dart:async';

/// Handler for one JSBridge method.
///
/// The returned value is the unwrapped result: the bridge adds the JSBridge
/// response envelope for v2 and returns the value directly for v1.
typedef BiliBridgeHandler = FutureOr<Object?> Function(
  Map<String, dynamic> data,
);

/// Registry of capabilities exposed to the page.
///
/// `global.getAllSupport` is generated from [methods], so a capability is only
/// advertised after it has been registered.
class BiliBridgeRegistry {
  final Map<String, BiliBridgeHandler> _handlers = {};

  Iterable<String> get methods => _handlers.keys;

  BiliBridgeHandler? handlerFor(String method) => _handlers[method];

  void register(String method, BiliBridgeHandler handler) {
    if (_handlers.containsKey(method)) {
      throw ArgumentError.value(method, 'method', 'already registered');
    }
    _handlers[method] = handler;
  }
}
