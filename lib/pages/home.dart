import 'package:admin/widget/navigation.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HomePage extends StatelessWidget {
  final Widget? child;

  const HomePage({super.key, this.child});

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
            child: child ?? Text('home page'),
          ),
      ]
    );
  }
}