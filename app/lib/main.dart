import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme.dart';
import 'features/dealer/dealer_app.dart';
import 'features/stage/plant_app.dart';
import 'features/stage/stage_page.dart';
import 'features/twin/twin_screen.dart';
import 'state/rescue.dart';

void main() => runApp(const ProviderScope(child: SpareSetuApp()));

final _router = GoRouter(routes: [
  GoRoute(
    path: '/',
    builder: (context, state) => const AdaptiveHome(),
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
        builder: (context, child) => TwinSync(child: child ?? const SizedBox()),
      );
}

/// Keeps the 3D twin in step with the rescue, on every screen.
class TwinSync extends ConsumerWidget {
  final Widget child;
  const TwinSync({super.key, required this.child});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tc = ref.read(twinProvider);
    ref.listen<RescueState>(rescueProvider, (prev, next) => syncTwin(tc, prev, next));
    return child;
  }
}
