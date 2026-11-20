import 'package:admin/config/store.dart';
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
    final theme = ShadTheme.of(context);
    return SizedBox(
      height: 200,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 底层背景图
          Image.network(banner.backgroundImage, fit: BoxFit.cover),
          // 上层渐变遮罩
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
            left: 80,
            child: Align(
              // alignment: Alignment.centerLeft,
              child: SizedBox(
                height: 100,
                child: Row(
                  // mainAxisSize: .min,
                  // crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ShadAvatar(
                      'assets/logo.png',
                      size: const Size.square(100),
                    ),
                    SizedBox(width: 18),
                    Column(
                      mainAxisAlignment: .spaceEvenly,
                      crossAxisAlignment: .start,
                      // mainAxisSize: .min,
                      // mainAxisAlignment: .spaceAround,
                      children: [
                        Text('Flutter Admin', style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w600
                        ),),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: 20,
                          ),
                          child: Row(
                            children: [
                              Text('关注：2'),
                              ShadSeparator.vertical(
                                thickness: 1,
                                margin: const EdgeInsets.only(left: 10, right: 10),
                                color: theme.colorScheme.mutedForeground,
                              ),
                              Text('粉丝：0'),
                              ShadSeparator.vertical(
                                thickness: 1,
                                margin: const EdgeInsets.only(left: 10, right: 10),
                                color: theme.colorScheme.mutedForeground,
                              ),
                              Text('获赞：20'),
                            ],
                          ),
                        ),
                        Text('uid: 236899423', style: TextStyle(
                          color: theme.colorScheme.mutedForeground
                        ),)
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
