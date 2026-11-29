import 'dart:async';

import 'package:admin/config/fetch.dart';
import 'package:admin/config/mock/mock.dart';
import 'package:admin/config/routes.dart';
import 'package:admin/config/storage.dart';
import 'package:admin/config/store.dart';
import 'package:admin/config/theme.dart';
import 'package:admin/widget/app_backdrop.dart';
import 'package:admin/widget/live_seek_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() async {
  // runApp 之前要读 asset（Mock.enable 里的 rootBundle），必须先把 binding 建起来
  WidgetsFlutterBinding.ensureInitialized();
  // 插件注册（BetterPlayerWindows.registerWith）在主函数之前就执行完了，
  // 这里用补丁层替换掉默认的 Windows 实现，屏蔽直播源的 seek。
  // Web 上编译到 stub，是个空操作。
  installLiveSeekGuard();
  await AppStorage.init();
  // 本地假数据，只在 kDebugMode 下生效，release 包里是空操作
  Mock.disable();
  // 云托管缩容到 0 时，启动阶段先静默预热，用户首屏操作时实例通常已就绪
  unawaited(Fetch.warmUp());
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: Consumer(
        builder: (context, ref, child) {
          final mode = ref.watch(themeModeProvider);
          final accent = ref.watch(appAccentProvider);
          return ShadApp.router(
            title: 'Chit Admin',
            themeMode: mode,
            theme: buildShadTheme(brightness: Brightness.light, accent: accent),
            darkTheme: buildShadTheme(
              brightness: Brightness.dark,
              accent: accent,
            ),
            // shadcn 主题色切换用一条柔和的缓动曲线，默认的线性太生硬
            themeCurve: Curves.easeOutCubic,
            // 底色由静态主题渐变绘制，这里放透明，背景才能透出来
            backgroundColor: Colors.transparent,
            builder: (context, child) =>
                AppBackdrop(child: child ?? const SizedBox.expand()),
            // ShadThemeData 放不下自定义颜色，Material 这一层单独对齐配色，
            // 并把 BannerTheme / AppSurfaceTheme 挂上去
            materialThemeBuilder: (context, theme) =>
                applyAppMaterialTheme(theme, accent),
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
