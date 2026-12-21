import 'package:PiliPlus/webview/bridge/bili_bridge_registry.dart';

/// A group of JSBridge methods sharing one method-name prefix.
abstract interface class BiliCapability {
  /// Method prefix, e.g. `ability` or `global`.
  String get namespace;

  /// Registers this capability's methods into [registry].
  void register(BiliBridgeRegistry registry);
}
