import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/webview/bridge/bili_bridge_registry.dart';
import 'package:PiliPlus/webview/capabilities/capability.dart';

/// `ability.*` methods.
class AbilityCapability implements BiliCapability {
  AbilityCapability(this._loadUrl);

  final Future<void> Function(String url) _loadUrl;

  @override
  String get namespace => 'ability';

  @override
  void register(BiliBridgeRegistry registry) {
    registry.register('ability.openScheme', _openScheme);
  }

  Future<Object?> _openScheme(Map<String, dynamic> data) async {
    final url = data['url'];
    if (url is! String || url.isEmpty) {
      throw ArgumentError('missing url');
    }
    if (!await _open(url)) {
      throw ArgumentError('unsupported url: $url');
    }
    return null;
  }

  Future<bool> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (uri.scheme == 'http' || uri.scheme == 'https') {
      await _loadUrl(url);
      return true;
    }
    if (uri.scheme == 'bilibili' && uri.host == 'browser') {
      final target = uri.queryParameters['url'];
      return target != null && await _open(target);
    }
    return PiliScheme.routePushFromUrl(url);
  }
}
