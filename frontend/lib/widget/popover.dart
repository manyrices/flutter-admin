import 'package:admin/config/config.dart';
import 'package:admin/config/store.dart';
import 'package:admin/widget/context_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class NavPopover extends StatefulWidget {
  const NavPopover({
    super.key,
    required this.contextMenu,
    required this.iconData,
    required this.popoverController,
  });
  final Widget contextMenu;
  final IconData iconData;
  final ShadPopoverController popoverController;
  @override
  State<NavPopover> createState() => _NavPopover();
}

class _NavPopover extends State<NavPopover> {
  @override
  void dispose() {
    widget.popoverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ShadPopover(
      controller: widget.popoverController,
      // 默认是 horizontal: 12, vertical: 6，这里统一为 6
      padding: const EdgeInsets.all(6),
      popover: (context) => widget.contextMenu,
      child: ShadIconButton.ghost(
        icon: Icon(widget.iconData, size: 18),
        onPressed: widget.popoverController.toggle,
      ),
    );
  }
}

class BoltMenu extends StatelessWidget {
  const BoltMenu({super.key, required this.popoverController});

  final ShadPopoverController popoverController;
  @override
  Widget build(BuildContext context) {
    return ContextMenu(
      entries: [
        ContextMenuEntry(
          label: '主题设置',
          selectedBackgroundColor: Colors.transparent,
          trailing: Consumer(
            builder: (context, ref, _) {
              final mode = ref.watch(themeModeProvider);
              final colorTheme = ShadTheme.of(context).colorScheme;
              return Row(
                children: [
                  ShadIconButton.ghost(
                    icon: const Icon(LucideIcons.sun, size: 18,),
                    backgroundColor: mode == ThemeMode.light ? colorTheme.border: null,
                    onPressed: () {
                      if (mode == ThemeMode.light) return;
                      ref.read(themeModeProvider.notifier).state = ThemeMode.light;
                    },
                  ),
                  ShadIconButton.ghost(
                    icon: const Icon(LucideIcons.moon, size: 18,),
                    backgroundColor: mode == ThemeMode.dark ? colorTheme.border: null,
                    onPressed: () {
                      if (mode == ThemeMode.dark) return;
                      ref.read(themeModeProvider.notifier).state = ThemeMode.dark;
                    },
                  ),
                ],
              );
            }
          ),
        ),
        ContextMenuEntry(
          label: '默认首页设置',
          children: [
            for (final item in headNavList.asMap().entries)
              ContextMenuEntry(
                label: '${item.value.name}频道',
                onPressed: () {
                  if (item.key != DefaultPageStorage.getIndex().value) {
                    DefaultPageStorage.setIndex(item.key);
                    popoverController.hide();
                  }
                },
                trailing: ShadCheckbox(
                  value: item.key == DefaultPageStorage.getIndex().value,
                  enabled: item.key != DefaultPageStorage.getIndex().value,
                  onChanged: (v) {
                    if (v == true) {
                      DefaultPageStorage.setIndex(item.key);
                      popoverController.hide();
                    }
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class BoltPopover extends StatelessWidget {
  const BoltPopover({super.key});
  @override
  Widget build(BuildContext context) {
    final popoverController = ShadPopoverController();
    final menu = BoltMenu(popoverController: popoverController);
    return NavPopover(
      contextMenu: menu,
      iconData: LucideIcons.bolt,
      popoverController: popoverController,
    );
  }
}

class DashboardPopover extends StatelessWidget {
  const DashboardPopover({super.key,});
  @override
  Widget build(BuildContext context) {
    final popoverController = ShadPopoverController();
    return NavPopover(
      contextMenu: ContextMenu(
        entries: [
          ContextMenuEntry(
            label: '关于我们',
            onPressed: () => popoverController.hide(),
          ),
          ContextMenuEntry(
            label: '创作服务',
            onPressed: () => popoverController.hide(),
          ),
          ContextMenuEntry(
            label: '开放平台',
            onPressed: () => popoverController.hide(),
          ),
        ],
      ),
      iconData: LucideIcons.layoutDashboard,
      popoverController: popoverController,
    );
  }
}

class QuestionPopover extends StatelessWidget {
  const QuestionPopover({super.key});
  @override
  Widget build(BuildContext context) {
    final popoverController = ShadPopoverController();
    return NavPopover(
      contextMenu: ContextMenu(
        entries: [
          ContextMenuEntry(
            label: '常见问题',
            onPressed: () => popoverController.hide(),
          ),
          ContextMenuEntry(
            label: '我的客服',
            onPressed: () => popoverController.hide(),
          ),
        ],
      ),
      iconData: LucideIcons.circleQuestionMark,
      popoverController: popoverController,
    );
  }
}
