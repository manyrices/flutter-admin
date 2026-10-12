import 'package:admin/config/theme.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class UserPage extends StatelessWidget {
  const UserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [UserInfo(), Text('user page')]);
  }
}

class UserInfo extends StatelessWidget {
  const UserInfo({super.key});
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
                      'https://p3-pc-sign.douyinpic.com/aweme-avatar/mosaic-legacy_3793_3131589739~tplv-8yspqt5zfm-300x300.webp?lk3s=93de098e&x-expires=1791864000&x-signature=9JrV8MP0O7SNa7mpl6ryvsVTBXE%3D&from=2480802190&s=profile&se=false&sc=avatar&l=20261011123727D42C9DD50D2372946B9B',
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
