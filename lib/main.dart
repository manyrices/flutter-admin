import 'package:admin/config/routes.dart';
import 'package:admin/config/storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
void main() async {
  await AppStorage.init();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: ShadApp.router(
        title: 'Chit Admin',
        routerConfig: appRouter,
      ),
    );
  }
}
