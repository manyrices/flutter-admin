import 'package:admin/widget/context_menu.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// 把 [ContextMenu] 放到 [ShadPopover] 的 popover 里并展开。
Future<TestGesture> _pumpPopoverMenu(
  WidgetTester tester,
  List<ContextMenuEntry> entries,
) async {
  final controller = ShadPopoverController();
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    ShadApp(
      home: Center(
        child: ShadPopover(
          controller: controller,
          child: ShadButton(
            onPressed: controller.toggle,
            child: const Text('open'),
          ),
          popover: (context) => ContextMenu(entries: entries),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();

  // hover 事件由 MouseTracker 在帧末统一派发，需要额外一帧才会触发 onEnter。
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  return gesture;
}

/// 把菜单贴到视口底部再展开：一级菜单接近底部时，高的子菜单放不下就会触发
/// 翻转，用来复现鼠标移入子菜单时 hover 丢失的问题。
Future<TestGesture> _pumpMenuAtBottom(
  WidgetTester tester,
  List<ContextMenuEntry> entries,
) async {
  final controller = ShadPopoverController();
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    ShadApp(
      home: Align(
        alignment: Alignment.bottomCenter,
        child: ShadPopover(
          controller: controller,
          child: ShadButton(
            onPressed: controller.toggle,
            child: const Text('open'),
          ),
          popover: (context) => ContextMenu(entries: entries),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();

  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  return gesture;
}

void main() {
  testWidgets('ContextMenu 可以在 ShadPopover 的 popover 中独立使用', (tester) async {
    await _pumpPopoverMenu(tester, const [
      ContextMenuEntry(label: '编辑'),
      ContextMenuEntry(label: '删除'),
    ]);

    expect(tester.takeException(), isNull);
    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('删除'), findsOneWidget);
  });

  testWidgets('点击叶子菜单项会触发回调', (tester) async {
    var pressed = false;
    await _pumpPopoverMenu(tester, [
      ContextMenuEntry(label: '编辑', onPressed: () => pressed = true),
    ]);

    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();

    expect(pressed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('多级子菜单可以逐层展开', (tester) async {
    final gesture = await _pumpPopoverMenu(tester, const [
      ContextMenuEntry(
        label: '更多',
        children: [
          ContextMenuEntry(
            label: '二级',
            children: [ContextMenuEntry(label: '三级')],
          ),
        ],
      ),
    ]);

    expect(find.text('二级'), findsNothing);

    await gesture.moveTo(tester.getCenter(find.text('更多')));
    await tester.pumpAndSettle();
    expect(find.text('二级'), findsOneWidget);

    await gesture.moveTo(tester.getCenter(find.text('二级')));
    await tester.pumpAndSettle();
    expect(find.text('三级'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('底部空间不足时子菜单上移而不是翻到一级菜单上方', (tester) async {
    final gesture = await _pumpMenuAtBottom(tester, [
      for (var i = 0; i < 6; i++) ContextMenuEntry(label: '一级$i'),
      ContextMenuEntry(
        label: '目标项',
        children: [
          for (var i = 0; i < 9; i++) ContextMenuEntry(label: '子项$i'),
        ],
      ),
    ]);

    final itemRect = tester.getRect(
      find.ancestor(
        of: find.text('目标项'),
        matching: find.byType(ShadContextMenuItem),
      ),
    );

    await gesture.moveTo(itemRect.center);
    await tester.pumpAndSettle();
    expect(find.text('子项0'), findsOneWidget);

    // 子菜单贴着目标项右侧展开，鼠标水平右移就应该落在子菜单上：
    // 若子菜单翻到上方，这一点既不在目标项内也不在子菜单内，hover 丢失。
    await gesture.moveTo(Offset(itemRect.right + 2, itemRect.center.dy));
    await tester.pumpAndSettle();

    expect(find.text('子项0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
