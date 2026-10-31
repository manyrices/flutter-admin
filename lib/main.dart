import 'package:admin/config/mock/mock.dart';
import 'package:admin/config/routes.dart';
import 'package:admin/config/storage.dart';
import 'package:admin/config/store.dart';
import 'package:admin/config/theme.dart';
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
          return ShadApp.router(
            title: 'Chit Admin',
            themeMode: mode,
            theme: ShadThemeData(
              brightness: Brightness.light,
              colorScheme: const ShadSlateColorScheme.light(),
            ),
            darkTheme: ShadThemeData(
              brightness: Brightness.dark,
              colorScheme: const ShadSlateColorScheme.dark(
                background: Color.fromARGB(255, 25, 27, 36)
              ),
            ),
            // ShadThemeData 放不下自定义颜色，这里把 BannerTheme 挂到 Material 主题上
            materialThemeBuilder: (context, theme) => theme.copyWith(
              extensions: [BannerTheme.forBrightness(theme.brightness)],
            ),
            routerConfig: appRouter,
          );
        }
      ),
    );
  }
}
