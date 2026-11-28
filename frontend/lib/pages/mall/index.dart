import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// 商城页：在页面内嵌淘宝首页。
///
/// 用 flutter_inappwebview 而不是 webview_flutter，因为后者只支持 Android /
/// iOS / macOS；本项目还要跑 Windows 桌面（WebView2）和 Web（iframe）。
class MallPage extends StatefulWidget {
  const MallPage({super.key});

  static final WebUri mallUrl = WebUri('https://www.taobao.com/');

  @override
  State<MallPage> createState() => _MallPageState();
}

class _MallPageState extends State<MallPage> {
  int _progress = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        InAppWebView(
          initialUrlRequest: URLRequest(url: MallPage.mallUrl),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            // 淘宝首页靠 UA 决定给移动端还是桌面端布局，跟随宿主环境即可
            useShouldOverrideUrlLoading: false,
          ),
          onProgressChanged: (controller, progress) {
            if (!mounted) return;
            setState(() => _progress = progress);
          },
        ),
        if (_progress < 100)
          LinearProgressIndicator(value: _progress / 100, minHeight: 2),
      ],
    );
  }
}
