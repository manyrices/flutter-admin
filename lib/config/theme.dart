import 'package:flutter/material.dart';

/// 用户页顶部横幅的渐变遮罩配色。
///
/// 通过 [ShadApp.materialThemeBuilder] 注册进亮/暗主题，
/// 页面里用 [BannerTheme.of] 读取，切换主题时自动跟随。
class BannerTheme extends ThemeExtension<BannerTheme> {
  const BannerTheme({
    required this.gradientColors,
    required this.backgroundImage,
  });

  /// 渐变颜色，与 user.dart 里的 stops 一一对应
  final List<Color> gradientColors;

  /// 横幅底层背景图
  final String backgroundImage;

  /// 暗色主题配色
  static const dark = BannerTheme(
    gradientColors: [
      Color(0xff1a1c27),
      Color(0xff1a1c27),
      Color(0x59202035),
      Color(0x33212139),
      Color(0xff161823),
    ],
    backgroundImage:
        'https://lf-douyin-pc-web.douyinstatic.com/obj/douyin-pc-web/ies/douyin_web/media/dark_bg_default.c3b38aac08f9a5b7.png',
  );

  /// 亮色主题配色
  static const light = BannerTheme(
    gradientColors: [
      Color(0xfffffffa),
      Color(0xfff9f9fa),
      Color(0x1af9f9fa),
      Color(0x33cccceb),
      Color(0xfff9f9fa),
    ],
    backgroundImage:
        'https://lf-douyin-pc-web.douyinstatic.com/obj/douyin-pc-web/ies/douyin_web/media/light_bg_default.5c64bda9944ab3aa.png',
  );
  
  /// 按主题亮度取对应配色
  static BannerTheme forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// 从当前主题读取，未注册时回退到亮色
  static BannerTheme of(BuildContext context) =>
      Theme.of(context).extension<BannerTheme>() ?? light;

  @override
  BannerTheme copyWith({List<Color>? gradientColors, String? backgroundImage}) =>
      BannerTheme(
        gradientColors: gradientColors ?? this.gradientColors,
        backgroundImage: backgroundImage ?? this.backgroundImage,
      );

  @override
  BannerTheme lerp(BannerTheme? other, double t) {
    if (other == null) return this;
    return BannerTheme(
      gradientColors: [
        for (var i = 0; i < gradientColors.length; i++)
          Color.lerp(gradientColors[i], other.gradientColors[i], t)!,
      ],
      // 图片没法插值，过渡到一半时直接换图
      backgroundImage: t < 0.5 ? backgroundImage : other.backgroundImage,
    );
  }
}
