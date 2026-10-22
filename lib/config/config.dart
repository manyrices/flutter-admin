import 'package:admin/pages/home/index.dart';
import 'package:admin/pages/message/index.dart';
import 'package:admin/pages/not_found.dart';
import 'package:admin/pages/follow/index.dart';
import 'package:admin/pages/live/index.dart';
import 'package:admin/pages/mall/index.dart';
import 'package:admin/pages/recommend/index.dart';
import 'package:admin/pages/shopping_cart.dart';
import 'package:admin/pages/user.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class NavInfo {
  NavInfo({
    required this.name,
    required this.link,
    required this.sourceBuilder,
    this.icon,
  });

  String name;
  String link;
  IconData? icon;
  Widget sourceBuilder;
}

List<NavInfo> tabList = [
  NavInfo( name: "首页", icon: LucideIcons.home, link: '/', sourceBuilder: HomePage(),),
  NavInfo( name: "消息", icon: LucideIcons.messageCircleMore, link: '/message', sourceBuilder: MessagePage(), ),
  NavInfo( name: "购物车", icon: LucideIcons.shoppingCart, link: '/shoppingCart', sourceBuilder: ShoppingCartPage(), ),
  NavInfo( name: "我的", icon: LucideIcons.userRound, link: '/user', sourceBuilder: UserPage(), ),
];

List<NavInfo> headNavList = [
  NavInfo(name: '商城', link: '/mall', sourceBuilder: MallPage()),
  NavInfo(name: '直播', link: '/live', sourceBuilder: LivePage()),
  NavInfo(name: '关注', link: '/follow', sourceBuilder: FollowPage()),
  NavInfo(name: '推荐', link: '/recommend', sourceBuilder: RecommendPage()),
];




final notFoundPage = NavInfo(name: '404', link: '/404', sourceBuilder: NotFoundPage());
final defaultTab = tabList[0].link;

