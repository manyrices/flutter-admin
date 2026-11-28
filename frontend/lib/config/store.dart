import 'package:admin/config/config.dart';
import 'package:admin/config/storage.dart';
import 'package:admin/config/theme.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 首页轮播控制器。全局单例，页面重建、布局切换时不会丢
final carouselControllerProvider = Provider<CarouselSliderController>(
  (ref) => CarouselSliderController(),
);

/// 首页当前频道下标
final pageIndexProvider = NotifierProvider<PageIndexNotifier, int>(
  PageIndexNotifier.new,
);

class PageIndexNotifier extends Notifier<int> {
  @override
  int build() => DefaultPageStorage.getIndex().value;

  void setIndex(int index) {
    if (index == state) return;
    state = index;
    // AppStorage.setInt(_storageKey, index);
  }
}
// 主题切换。读写都落盘，重开应用保持上次的选择。
const _themeModeKey = 'themeMode';
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return switch (AppStorage.getString(_themeModeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == state) return;
    state = mode;
    await AppStorage.setString(_themeModeKey, mode.name);
  }
}

// 主题强调色
const _accentKey = 'appAccent';
final appAccentProvider = NotifierProvider<AppAccentNotifier, AppAccent>(
  AppAccentNotifier.new,
);

class AppAccentNotifier extends Notifier<AppAccent> {
  @override
  AppAccent build() {
    final stored = AppStorage.getString(_accentKey);
    return AppAccent.values.asNameMap()[stored] ?? AppAccent.aurora;
  }

  Future<void> setAccent(AppAccent accent) async {
    if (accent == state) return;
    state = accent;
    await AppStorage.setString(_accentKey, accent.name);
  }
}

class DefaultPageStorage {
  static ValueNotifier<int> getIndex() {
    final index = AppStorage.getInt('defaultPageIndex') ?? headNavList.length - 1;
    return ValueNotifier(index);
  }
  static Future<void> setIndex(int index) async {
    await AppStorage.setInt('defaultPageIndex', index);
  }
}

final layoutExpanded = ValueNotifier<bool>(false);

final isLogin = ValueNotifier(false);