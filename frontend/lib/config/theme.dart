import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 可切换的主题强调色。
///
/// [light]/[dark] 分别是浅色、深色模式下的主色；[mesh] 是背景光晕用的
/// 一组装饰色，页面背景和用户页横幅都从这里取色，切换主题色时整屏跟随变化。
enum AppAccent {
  aurora(
    label: '极光',
    light: Color(0xff0d9488),
    dark: Color(0xff2dd4bf),
    mesh: [
      Color(0xff22d3ee),
      Color(0xff34d399),
      Color(0xff818cf8),
      Color(0xff38bdf8),
    ],
  ),
  violet(
    label: '紫罗兰',
    light: Color(0xff7c3aed),
    dark: Color(0xffa78bfa),
    mesh: [
      Color(0xffa78bfa),
      Color(0xfff472b6),
      Color(0xff60a5fa),
      Color(0xff8b5cf6),
    ],
  ),
  sunset(
    label: '落日',
    light: Color(0xffea580c),
    dark: Color(0xfffb923c),
    mesh: [
      Color(0xfffb923c),
      Color(0xfff472b6),
      Color(0xfffacc15),
      Color(0xfff97316),
    ],
  ),
  rose(
    label: '玫瑰',
    light: Color(0xffe11d48),
    dark: Color(0xfffb7185),
    mesh: [
      Color(0xfffb7185),
      Color(0xffc084fc),
      Color(0xfffda4af),
      Color(0xfff43f5e),
    ],
  );

  const AppAccent({
    required this.label,
    required this.light,
    required this.dark,
    required this.mesh,
  });

  final String label;
  final Color light;
  final Color dark;
  final List<Color> mesh;

  /// 当前亮度下的主色
  Color primary(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// 主色上的前景色。浅色模式的主色都足够深，用白字；深色模式的主色偏亮，
  /// 用近黑的深色字，保证按钮文字对比度。
  Color onPrimary(Brightness brightness) =>
      brightness == Brightness.dark ? const Color(0xff06121a) : Colors.white;
}

/// 全局中性色。亮色不再用纯白，带一点点冷灰/蓝调，配合背景光晕更有层次。
class AppColors {
  static const lightBackground = Color(0xfff6f8fc);
  static const lightCard = Color(0xffffffff);
  static const lightSurface = Color(0xffedf1f8);
  static const lightForeground = Color(0xff0b1220);
  static const lightMutedForeground = Color(0xff5a6478);
  static const lightBorder = Color(0xffe1e6f0);

  static const darkBackground = Color(0xff151822);
  static const darkCard = Color(0xff1b1f2c);
  static const darkSurface = Color(0xff232838);
  static const darkForeground = Color(0xffe9edf5);
  static const darkMutedForeground = Color(0xff97a1b6);
  static const darkBorder = Color(0xff2b3143);

  static Color background(Brightness b) =>
      b == Brightness.dark ? darkBackground : lightBackground;
  static Color card(Brightness b) =>
      b == Brightness.dark ? darkCard : lightCard;
  static Color foreground(Brightness b) =>
      b == Brightness.dark ? darkForeground : lightForeground;
  static Color mutedForeground(Brightness b) =>
      b == Brightness.dark ? darkMutedForeground : lightMutedForeground;
  static Color border(Brightness b) =>
      b == Brightness.dark ? darkBorder : lightBorder;
}

/// 构建 shadcn 主题。
///
/// 在 slate 中性色基础上覆盖主色、选中色、边框和圆角，保持 shadcn 组件
/// 原生行为不变，只让整体观感更活泼。
ShadThemeData buildShadTheme({
  required Brightness brightness,
  required AppAccent accent,
}) {
  final isDark = brightness == Brightness.dark;
  final primary = accent.primary(brightness);
  final background = AppColors.background(brightness);
  final card = AppColors.card(brightness);
  final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
  final foreground = AppColors.foreground(brightness);
  final mutedForeground = AppColors.mutedForeground(brightness);
  final border = AppColors.border(brightness);

  // 选中/悬停底色：主色与背景按亮度混合出低饱和的色块
  final selection = Color.alphaBlend(
    primary.withValues(alpha: isDark ? 0.30 : 0.14),
    background,
  );
  final accentBackground = Color.alphaBlend(
    primary.withValues(alpha: isDark ? 0.16 : 0.08),
    background,
  );

  return ShadThemeData(
    brightness: brightness,
    radius: BorderRadius.circular(10),
    textTheme: ShadTextTheme(family: 'NotoSansSC'),
    colorScheme: ShadColorScheme(
      background: background,
      foreground: foreground,
      card: card,
      cardForeground: foreground,
      popover: card,
      popoverForeground: foreground,
      primary: primary,
      primaryForeground: accent.onPrimary(brightness),
      secondary: surface,
      secondaryForeground: foreground,
      muted: surface,
      mutedForeground: mutedForeground,
      accent: accentBackground,
      accentForeground: primary,
      destructive: const Color(0xffef4444),
      destructiveForeground: Colors.white,
      border: border,
      input: border,
      ring: primary,
      selection: selection,
    ),
  );
}

/// 只作用于 Material 这一层的外观配置。
///
/// ShadThemeData 管不到 Material 的 Card/AppBar/Scaffold，单独在这里把
/// 卡片、AppBar、分割线、字体对齐到同一套配色，并挂上两个 ThemeExtension。
ThemeData applyAppMaterialTheme(ThemeData base, AppAccent accent) {
  final brightness = base.brightness;
  final card = AppColors.card(brightness);
  final border = AppColors.border(brightness);
  final fontTheme = base.textTheme.apply(fontFamily: 'NotoSansSC');

  return base.copyWith(
    // 页面背景交给全局极光背景绘制，Scaffold 透明后光晕才能透出来
    scaffoldBackgroundColor: Colors.transparent,
    cardColor: card,
    dialogTheme: DialogThemeData(backgroundColor: card),
    dividerColor: border,
    appBarTheme: const AppBarThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: border),
      ),
    ),
    textTheme: fontTheme,
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'NotoSansSC'),
    extensions: [
      BannerTheme.forBrightness(brightness),
      AppSurfaceTheme.forTheme(accent, brightness),
    ],
  );
}

/// 页面背景（极光光晕）用到的主题扩展。
///
/// 颜色参与 [ThemeData.lerp]，切明暗 / 换主题色时由框架自动插值，
/// 光晕颜色因此是连续过渡而不是瞬间跳变。
class AppSurfaceTheme extends ThemeExtension<AppSurfaceTheme> {
  const AppSurfaceTheme({
    required this.accent,
    required this.brightness,
    required this.aurora,
    required this.surfaceTop,
    required this.surfaceBottom,
  });

  final AppAccent accent;
  final Brightness brightness;

  /// 光晕装饰色，通常 4 个
  final List<Color> aurora;

  /// 背景基础渐变
  final Color surfaceTop;
  final Color surfaceBottom;

  static AppSurfaceTheme forTheme(AppAccent accent, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return AppSurfaceTheme(
      accent: accent,
      brightness: brightness,
      aurora: accent.mesh,
      surfaceTop: isDark ? const Color(0xff1a1e2a) : const Color(0xfff9fbff),
      surfaceBottom: isDark ? const Color(0xff10131b) : const Color(0xffedf1f9),
    );
  }

  static AppSurfaceTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppSurfaceTheme>() ??
        forTheme(AppAccent.aurora, theme.brightness);
  }

  @override
  AppSurfaceTheme copyWith({
    AppAccent? accent,
    Brightness? brightness,
    List<Color>? aurora,
    Color? surfaceTop,
    Color? surfaceBottom,
  }) {
    return AppSurfaceTheme(
      accent: accent ?? this.accent,
      brightness: brightness ?? this.brightness,
      aurora: aurora ?? this.aurora,
      surfaceTop: surfaceTop ?? this.surfaceTop,
      surfaceBottom: surfaceBottom ?? this.surfaceBottom,
    );
  }

  @override
  AppSurfaceTheme lerp(AppSurfaceTheme? other, double t) {
    if (other == null) return this;
    final length = aurora.length < other.aurora.length
        ? aurora.length
        : other.aurora.length;
    return AppSurfaceTheme(
      accent: t < 0.5 ? accent : other.accent,
      brightness: t < 0.5 ? brightness : other.brightness,
      aurora: [
        for (var i = 0; i < length; i++)
          Color.lerp(aurora[i], other.aurora[i], t)!,
      ],
      surfaceTop: Color.lerp(surfaceTop, other.surfaceTop, t)!,
      surfaceBottom: Color.lerp(surfaceBottom, other.surfaceBottom, t)!,
    );
  }
}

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
      Color(0xff151822),
      Color(0xff151822),
      Color(0x991b1f2c),
      Color(0x661e2333),
      Color(0xff151822),
    ],
    backgroundImage:
        'https://lf-douyin-pc-web.douyinstatic.com/obj/douyin-pc-web/ies/douyin_web/media/dark_bg_default.c3b38aac08f9a5b7.png',
  );

  /// 亮色主题配色
  static const light = BannerTheme(
    gradientColors: [
      Color(0xfff9fbff),
      Color(0xfff9fbff),
      Color(0x1af9fbff),
      Color(0x33ccdaeb),
      Color(0xfff6f8fc),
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
