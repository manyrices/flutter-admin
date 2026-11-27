import 'package:admin/widget/expandable_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const _longText =
    '这是一段很长的签名文本，用来测试折叠与展开的逻辑。'
    '它需要占据好几行的宽度，从而在窄容器里触发行数溢出。';

Future<void> _pumpExpandableText(
  WidgetTester tester, {
  required String text,
  double width = 160,
}) async {
  await tester.pumpWidget(
    ShadApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, child: ExpandableText(text)),
      ),
    ),
  );
}

void main() {
  testWidgets('文本没有超出时既不折叠也不显示展开入口', (tester) async {
    await _pumpExpandableText(tester, text: '你好');

    expect(find.text('展开'), findsNothing);
    expect(find.text('收起'), findsNothing);
    expect(tester.widget<Text>(find.text('你好')).maxLines, 2);
  });

  testWidgets('文本超出时折叠，点击展开后显示全文，再次点击收起', (tester) async {
    await _pumpExpandableText(tester, text: _longText);

    // 折叠：Text 被限制为 2 行，并显示「展开」。
    expect(tester.widget<Text>(find.text(_longText)).maxLines, 2);
    expect(find.text('展开'), findsOneWidget);

    await tester.tap(find.text('展开'));
    await tester.pumpAndSettle();

    // 展开：行数限制被移除，入口变为「收起」。
    expect(tester.widget<Text>(find.text(_longText)).maxLines, isNull);
    expect(find.text('收起'), findsOneWidget);
    expect(find.text('展开'), findsNothing);

    await tester.tap(find.text('收起'));
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.text(_longText)).maxLines, 2);
    expect(find.text('展开'), findsOneWidget);
  });

  testWidgets('放在 LayoutGrid 的 auto 行中不会因 intrinsic 尺寸报错', (tester) async {
    // 复现 follow 页的用法：LayoutGrid 会给每个子项算 intrinsic 高度，
    // 而 LayoutBuilder 本身不支持 intrinsic 尺寸。
    await tester.pumpWidget(
      ShadApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: LayoutGrid(
              areas: '''
                nickname
                extra
              ''',
              columnSizes: [1.fr],
              rowSizes: [auto, auto],
              rowGap: 8,
              children: [
                const Text('昵称').inGridArea('nickname'),
                const ExpandableText(_longText).inGridArea('extra'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('展开'), findsOneWidget);

    // 展开会让行变高，同样不应该触发 intrinsic / 溢出错误。
    await tester.tap(find.text('展开'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('收起'), findsOneWidget);
  });
}
