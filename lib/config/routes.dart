import 'package:admin/config/config.dart';
import 'package:admin/pages/layout/index.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AdaptiveLayout(child: child),
      routes: [
        for (final page in tabList)
          GoRoute(path: page.link, builder: (context, state) => page.sourceBuilder)
      ],
    ),
  ],
);