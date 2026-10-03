import 'package:admin/pages/follow/index.dart';
import 'package:admin/pages/home.dart';
import 'package:admin/pages/live/index.dart';
import 'package:admin/pages/mall/index.dart';
import 'package:admin/pages/message.dart';
import 'package:admin/pages/recommend/index.dart';
import 'package:admin/pages/shoppingCart.dart';
import 'package:admin/pages/user.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';



List<({String name, IconData icon, String link, Widget source})> TabList = [
  (name: "首页", icon: LucideIcons.home, link: '/', source: const HomePage()),
  (name: "消息", icon: LucideIcons.messageCircleMore, link: '/message', source: MessagePage()),
  (name: "购物车", icon: LucideIcons.shoppingCart, link: '/shoppingCart', source: ShoppingCartPage()),
  (name: "我的", icon: LucideIcons.userRound, link: '/user', source: UserPage()),
];

List<({String name, String link, Widget source})> HeadNavList = [
  (name: '商城', link: '/mall', source: MallPage()),
  (name: '直播', link: '/live', source: LivePage()),
  (name: '关注', link: '/follow', source: FollowPage()),
  (name: '推荐', link: '/recommend', source: RecommendPage()),
];