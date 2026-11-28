import 'package:admin/config/theme.dart';
import 'package:admin/pages/user/sign.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {

  @override
  void initState() {
    super.initState();
    // 在当前这一帧渲染、布局绘制完成之后执行回调（只执行一次）
    // WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowSignDialog());
  }

  // void _maybeShowSignDialog() {
  //   if (!mounted || isLogin.value) return;
  //   showSignDialog(context);
  // }

  @override
  Widget build(BuildContext context) {
    return Column(children: [UserBanner(), Expanded(child: Center(child: Sign()))]);
  }
}

class UserBanner extends StatelessWidget {
  const UserBanner({super.key});
  @override
  Widget build(BuildContext context) {
    final banner = BannerTheme.of(context);
    final surface = AppSurfaceTheme.of(context);
    final theme = ShadTheme.of(context);
    final scheme = theme.colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 600;
    final avatarSize = compact ? 82.0 : 100.0;

    return SizedBox(
      height: compact ? 186 : 210,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 背景图加载失败时退回主题渐变，横幅不会出现空白
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [surface.surfaceTop, surface.surfaceBottom],
                ),
              ),
            ),
            Image.network(
              banner.backgroundImage,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.expand(),
            ),
            // 原横幅的渐变遮罩，保证文字可读
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: banner.gradientColors,
                  stops: const [0.0, 0.28, 0.6463, 0.86, 1.0],
                ),
              ),
            ),
            Positioned.fill(
              left: compact ? 20 : 80,
              right: 16,
              child: Align(
                alignment: Alignment.centerLeft,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 12),
                      child: child,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 头像外圈用主题色渐变描边 + 柔光
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              surface.aurora[0],
                              surface.aurora[2],
                              scheme.primary,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.28),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: ShadAvatar(
                          'assets/logo.png',
                          size: Size.square(avatarSize - 6),
                        ),
                      ),
                      const SizedBox(width: 18),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Flutter Admin',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: compact ? 24 : 30,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _Stat(label: '关注', value: '2', color: scheme.primary),
                                  _Stat(label: '粉丝', value: '0', color: scheme.primary),
                                  _Stat(label: '获赞', value: '20', color: scheme.primary),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.secondary.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: scheme.border.withValues(alpha: 0.7),
                                ),
                              ),
                              child: Text(
                                'uid: 236899423',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: scheme.mutedForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 18),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: scheme.mutedForeground),
          ),
        ],
      ),
    );
  }
}
