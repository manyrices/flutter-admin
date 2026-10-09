import 'package:admin/config/config.dart';
import 'package:admin/widget/contextMenu.dart';
import 'package:flutter/widgets.dart';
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
          selectedBackgroundColor: const Color.from(alpha: 0, red: 0, green: 0, blue: 0),
          trailing: Row(
            children: [
              ShadIconButton.ghost(
                icon: const Icon(LucideIcons.sun),
                onPressed: () => print('Outline'),
              ),
              ShadIconButton.ghost(
                icon: const Icon(LucideIcons.moon),
                onPressed: () => print('Outline'),
              ),
            ],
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
