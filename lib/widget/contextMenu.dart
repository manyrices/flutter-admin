import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 菜单项数据模型，[children] 非空时自动渲染为子菜单，层级不限。
class ContextMenuEntry {
  const ContextMenuEntry({
    required this.label,
    this.icon,
    this.trailing,
    this.onPressed,
    this.enabled = true,
    this.children = const [],
    this.selectedBackgroundColor
  });

  /// 菜单文案。
  final String label;

  /// 左侧图标。
  final IconData? icon;

  /// 右侧自定义内容，仅在没有子菜单时生效（有子菜单时右侧固定为展开箭头）。
  final Widget? trailing;

  /// 点击回调，有子菜单时不会触发。
  final VoidCallback? onPressed;

  final bool enabled;

  final List<ContextMenuEntry> children;

  bool get hasChildren => children.isNotEmpty;

  final Color? selectedBackgroundColor;
}

/// 独立的多级菜单组件。
///
/// 直接包一层 [ShadContextMenu]，用于满足 [ShadContextMenuItem] 对
/// `ShadContextMenuState` 祖先节点的依赖（该节点只在 [ShadContextMenu] 的
/// `items` 非空时才提供），因此可以脱离右键菜单，在 [ShadPopover] 的
/// `popover`、[ShadDialog] 等任意位置使用。
class ContextMenu extends StatelessWidget {
  const ContextMenu({
    super.key,
    required this.entries,
    this.minWidth = 128,
  });

  final List<ContextMenuEntry> entries;

  /// 菜单最小宽度，与 [ShadContextMenu] 的默认值一致。
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    return ShadContextMenu(
      // 这里的菜单永不展示，只用来给下面的菜单项提供 ShadContextMenuState。
      // items 为空时 ShadContextMenu 会直接返回 child，不会注入 provider，
      // 所以必须给一个占位 item。
      visible: false,
      items: const [SizedBox.shrink()],
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        // ShadContextMenuItem 内部的按钮宽度是 double.infinity，
        // 需要由 IntrinsicWidth 收窄成实际内容宽度。
        child: IntrinsicWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final entry in entries) _ContextMenuEntryItem(entry: entry),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContextMenuEntryItem extends StatelessWidget {
  const _ContextMenuEntryItem({required this.entry, this.isSubmenu = false});

  final ContextMenuEntry entry;

  /// 是否处于子菜单层级，只影响 [ShadContextMenuItem] 默认锚点的微调量。
  final bool isSubmenu;

  /// 子菜单锚点，与 [ShadContextMenuItem] 的默认值一致，但补了一个 fallback。
  ///
  /// 默认锚点在下方空间不足时会被 [ShadPositionDelegate] 整个翻到一级菜单
  /// 上方（两者之间还留了 5px 空隙），鼠标横向移入时会先离开一级菜单的
  /// hover 区域，子菜单因此提前消失。fallback 让子菜单在放不下时改为贴着
  /// 一级菜单右侧整体上移、底边与一级菜单底边对齐：此时子菜单必然覆盖
  /// 一级菜单的纵向范围，鼠标横向移动就能直接落在子菜单上。
  ShadAnchorAuto get _anchor => ShadAnchorAuto(
    offset: Offset(-8, isSubmenu ? -5 : -3),
    targetAnchor: Alignment.topRight,
    followerAnchor: Alignment.bottomRight,
    fallback: const ShadAnchorAuto(
      offset: Offset(-10, 0),
      targetAnchor: Alignment.bottomRight,
      followerAnchor: Alignment.topRight,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ShadContextMenuItem(
      anchor: _anchor,
      enabled: entry.enabled,
      leading: entry.icon == null ? null : Icon(entry.icon, size: 16),
      selectedBackgroundColor: entry.selectedBackgroundColor ?? ShadTheme.of(context).colorScheme.secondary,
      trailing: entry.hasChildren
          ? const Icon(LucideIcons.chevronRight, size: 16)
          : entry.trailing,
      onPressed: entry.hasChildren ? null : entry.onPressed,
      items: [
        for (final child in entry.children)
          _ContextMenuEntryItem(entry: child, isSubmenu: true),
      ],
      child: Text(entry.label),
    );
  }
}
