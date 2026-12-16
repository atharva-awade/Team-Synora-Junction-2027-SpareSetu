import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../state/rescue.dart';
import '../home/home_screen.dart';
import '../rescue/rescue_screen.dart';
import '../store/store_screen.dart';
import '../twin/twin_screen.dart';
import '../voice/voice_screen.dart';

/// The Plant login. Embeddable: no router needed inside.
class PlantApp extends ConsumerStatefulWidget {
  const PlantApp({super.key});
  @override
  ConsumerState<PlantApp> createState() => _PlantAppState();
}

class _PlantAppState extends ConsumerState<PlantApp> {
  int tab = 0;
  void go(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    final lx = ref.watch(lxProvider);
    // When a line stops, jump straight to the rescue.
    ref.listen(rescueProvider, (prev, next) {
      if (prev != null && !prev.halted && next.halted && tab != 1) go(1);
    });
    final tabs = <(String, IconData)>[
      (lx.t('home'), Icons.home),
      (lx.t('rescue'), Icons.support),
      (lx.t('store'), Icons.inventory_2),
      (lx.t('twin'), Icons.view_in_ar),
      (lx.t('voice'), Icons.mic),
    ];
    return Container(
      color: C.concrete,
      child: Column(children: [
        Expanded(
          child: IndexedStack(index: tab, children: [
            HomeScreen(goRescue: () => go(1)),
            RescueScreen(goHome: () => go(0)),
            const StoreScreen(),
            TwinScreen(goRescue: () => go(1)),
            VoiceScreen(goRescue: () => go(1)),
          ]),
        ),
        Container(
          decoration: const BoxDecoration(
            color: C.surface,
            border: Border(top: BorderSide(color: C.line, width: 1.2)),
          ),
          child: Row(children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: InkWell(
                  onTap: () => go(i),
                  child: SizedBox(
                    height: 58,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        height: 3, width: 28,
                        margin: const EdgeInsets.only(bottom: 4),
                        color: tab == i ? C.yellow : Colors.transparent,
                      ),
                      Icon(tabs[i].$2, size: 22, color: tab == i ? C.graphite : C.steel),
                      Text(tabs[i].$1,
                          style: T.label.copyWith(color: tab == i ? C.graphite : C.steel, fontSize: 11)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}
