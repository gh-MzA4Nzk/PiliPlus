import 'package:PiliPlus/webview/bridge/bili_bridge_registry.dart';
import 'package:PiliPlus/webview/capabilities/capability.dart';

/// `global.*` methods. `global.getAllSupport` itself is part of the bridge
/// protocol and is handled by the bridge, not registered here.
class GlobalCapability implements BiliCapability {
  const GlobalCapability();

  @override
  String get namespace => 'global';

  @override
  void register(BiliBridgeRegistry registry) {
    // PiliNara already replaces the page content inside the same WebView, so
    // the page must not close the route after opening a target.
    registry.register('global.closeBrowser', (_) => null);
  }
}
