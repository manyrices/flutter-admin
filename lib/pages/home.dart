import 'package:admin/config/config.dart';
import 'package:admin/config/store.dart';
import 'package:admin/widget/navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ShadResizablePanelGroup(
      axis: Axis.vertical,
      dividerColor: const Color.fromARGB(00, 00, 00, 00),
      children: [
        ShadResizablePanel(
            id: 0,
            defaultSize: .1,
            minSize: .1,
            maxSize: .1,
            child: HeaderNav(),

          ),
          ShadResizablePanel(
            id: 1,
            defaultSize: .9,
            maxSize: .9,
            child: AnimationComponent(),
          ),
      ]
    );
  }
}



class AnimationComponent extends ConsumerStatefulWidget {
  const AnimationComponent({super.key});

  @override
  ConsumerState<AnimationComponent> createState() => _AnimationComponent();
}

class _AnimationComponent extends ConsumerState<AnimationComponent> {
  @override
  Widget build(BuildContext context) {
    final currentLink = ref.watch(TabLinkProvider);
    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          reverseDuration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            );
          },
          child: _BuildPage(
            key: ValueKey(currentLink),
          ),
        )
      ],
    );
  }
}

class _BuildPage extends ConsumerWidget {
  const _BuildPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navText = ref.watch(TabLinkProvider);
    return getNavPage(navText);
  }
}

Widget getNavPage(String link) {
  final navItem = headNavList.firstWhere(
    (item) => item.link == link,
    orElse: () => notFoundPage,
  );
  return navItem.sourceBuilder;
}