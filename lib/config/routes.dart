import 'package:admin/config/config.dart';
import 'package:admin/pages/home.dart';
import 'package:admin/pages/layout.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/mall',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AdaptiveLayout(child: child),
      routes: [
        for (final page in TabList)
          if (page.link == '/')
            GoRoute(
              path: page.link, 
              builder: (context, state) => page.source,
              routes: [
                for (final page in HeadNavList)
                  GoRoute(
                    path: page.link,
                    builder: (context, state) => HomePage(
                      child: page.source,
                    ),
                  )
              ]
          )
          else 
            GoRoute(path: page.link, builder: (context, state) => page.source)

      ],
    ),
  ],
);