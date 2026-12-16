import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme.dart';
import 'features/dealer/dealer_app.dart';
import 'features/stage/plant_app.dart';
import 'features/stage/stage_page.dart';

void main() => runApp(const ProviderScope(child: SpareSetuApp()));

final _router = GoRouter(routes: [
  GoRoute(
    path: '/',
    builder: (context, state) => LayoutBuilder(
      builder: (context, box) => box.maxWidth >= 1000
          ? const StagePage()
          : const Scaffold(body: SafeArea(child: PlantApp())),
    ),
  ),
  GoRoute(path: '/stage', builder: (_, __) => const StagePage()),
  GoRoute(path: '/plant', builder: (_, __) => const Scaffold(body: SafeArea(child: PlantApp()))),
  GoRoute(path: '/dealer', builder: (_, __) => const Scaffold(body: SafeArea(child: DealerApp()))),
]);

class SpareSetuApp extends StatelessWidget {
  const SpareSetuApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'SpareSetu',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        routerConfig: _router,
      );
}
