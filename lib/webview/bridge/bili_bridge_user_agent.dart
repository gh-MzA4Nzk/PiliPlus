import 'dart:io';

import 'package:PiliPlus/http/browser_ua.dart';

/// User-Agent strategy used by the experimental WebView App container.
enum BiliWebViewUaMode {
  /// A mobile Bilibili app UA. Mobile pages (including activity pages) render
  /// in their mobile in-app layout on every platform.
  mobile,

  /// A desktop browser UA with the `BiliApp` marker. Pages keep their desktop
  /// layout while still detecting the in-app environment.
  desktop,
}

abstract final class BiliBridgeUserAgent {
  static const androidApp =
      '${BrowserUa.mob} os/android build/8430300 osVer/10 sdkInt/29 '
      'network/2 BiliApp/8430300 mobi_app/android_q channel/master '
      'innerVer/8430300';

  static const iosApp =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 '
      'BiliApp/8430300 mobi_app/iphone channel/master innerVer/8430300';

  static const desktopApp =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
      'AppleWebKit/537.36 (KHTML, like Gecko) '
      'Chrome/120.0.0.0 Safari/537.36 BiliApp/8430300 innerVer/8430300';

  static String resolve(BiliWebViewUaMode mode) {
    return switch (mode) {
      BiliWebViewUaMode.mobile => Platform.isIOS ? iosApp : androidApp,
      BiliWebViewUaMode.desktop => desktopApp,
    };
  }
}
