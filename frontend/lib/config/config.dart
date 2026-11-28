import 'package:admin/pages/home/index.dart';
import 'package:admin/pages/chat/index.dart';
import 'package:admin/pages/layout/chat_button.dart';
import 'package:admin/pages/not_found.dart';
import 'package:admin/pages/follow/index.dart';
import 'package:admin/pages/live/index.dart';
import 'package:admin/pages/mall/index.dart';
import 'package:admin/pages/recommend/index.dart';
import 'package:admin/pages/order/index.dart';
import 'package:admin/pages/user/index.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class NavInfo {
  NavInfo({
    required this.name,
    required this.link,
    required this.sourceBuilder,
    this.icon,
    this.keepAlive = true,
    this.customButton,
  });

  String name;
  String link;
  IconData? icon;
  Widget sourceBuilder;
  Widget? customButton;

  /// 头部轮播页是否保活。直播页这类需要随离开而释放资源的页面应设为 false。
  bool keepAlive;
}

List<NavInfo> tabList = [
  NavInfo(
    name: "首页",
    icon: LucideIcons.home,
    link: '/',
    sourceBuilder: HomePage(),
  ),
  NavInfo(
    name: "消息",
    icon: LucideIcons.messageCircleMore,
    link: '/chat',
    sourceBuilder: ChatPage(),
    customButton: ChatButton()
  ),
  NavInfo(
    name: "订单",
    icon: LucideIcons.shoppingCart,
    link: '/shoppingCart',
    sourceBuilder: OrderPage(),
  ),
  NavInfo(
    name: "我的",
    icon: LucideIcons.userRound,
    link: '/user',
    sourceBuilder: UserPage(),
  ),
];

List<NavInfo> headNavList = [
  NavInfo(name: '商城', link: '/mall', sourceBuilder: MallPage()),
  NavInfo(
    name: '直播',
    link: '/live',
    sourceBuilder: LivePage(),
    keepAlive: false,
  ),
  NavInfo(name: '关注', link: '/follow', sourceBuilder: FollowPage()),
  NavInfo(name: '推荐', link: '/recommend', sourceBuilder: RecommendPage()),
];

final notFoundPage = NavInfo(
  name: '404',
  link: '/404',
  sourceBuilder: NotFoundPage(),
);
final defaultTab = tabList[0].link;
