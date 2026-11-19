import 'package:admin/config/config.dart';
import 'package:admin/config/storage.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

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
// 主题切换
final themeModeProvider = StateProvider<ThemeMode> (
  (ref) => ThemeMode.system
);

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