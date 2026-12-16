import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/seed.dart';
import '../../domain/ranking.dart';
import '../../state/rescue.dart';
import '../../widgets/ui.dart';
import '../dealer/dealer_app.dart';
import '../track/map_view.dart';
import 'plant_app.dart';

/// Demo Stage: plant phone, dealer phone and live tracking side by side.
class StagePage extends ConsumerWidget {
  const StagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(rescueProvider);
    final c = ref.read(rescueProvider.notifier);
    return Scaffold(
      backgroundColor: C.concrete,
      body: SafeArea(
        child: Column(children: [
          if (s.halted) const HazardStripe(),
          Container(
            color: C.surface,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('SpareSetu', style: T.h1),
                Text('No line stops for want of a part · Junction 2027 · Team Synora', style: T.small),
              ]),
              const Spacer(),
              const DemoBadge(),
              const SizedBox(width: 12),
              SmallButton('Reset', onTap: c.reset),
            ]),
          ),
          Container(height: 1.2, color: C.line),
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final h = box.maxHeight - 40;
              final w = h * 0.5;
              return Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(20),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    _Phone(label: 'PLANT · Engineer', width: w, height: h, child: const PlantApp()),
                    const SizedBox(width: 28),
                    _Phone(label: 'DEALER · Gupta Bearing House', width: w, height: h, child: const DealerApp()),
                    const SizedBox(width: 28),
                    SizedBox(width: 420, height: h, child: _Board(s: s)),
                  ]),
                ),
              );
            }),
          ),
        ]),
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  final String label;
  final double width, height;
  final Widget child;
  const _Phone({required this.label, required this.width, required this.height, required this.child});
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        Text(label, style: T.label),
        const SizedBox(height: 6),
        Container(
          width: width.clamp(320, 460), height: height - 24,
          decoration: BoxDecoration(
            border: Border.all(color: C.graphite, width: 6),
            borderRadius: BorderRadius.circular(28),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(size: Size(width.clamp(320, 460), height - 24)),
              child: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => Scaffold(body: child)),
              ),
            ),
          ),
        ),
      ]);
}

class _Board extends StatelessWidget {
  final RescueState s;
  const _Board({required this.s});
  @override
  Widget build(BuildContext context) {
    final w = s.winner;
    final tracking = s.phase == Phase.tracking || s.phase == Phase.delivered;
    return ListView(children: [
      Panel(
        border: s.halted ? C.red : C.line,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('DOWNTIME METER', style: T.label),
          Text(rupees(s.cost), style: T.big.copyWith(color: s.halted ? C.red : C.graphite)),
          Text(s.halted ? 'Line stopped ${clock(s.downtime)}' : s.phase == Phase.delivered ? 'Back up after ${clock(s.downtime)}' : 'All lines running', style: T.small),
        ]),
      ),
      const SizedBox(height: 12),
      Text('LIVE TRACKING', style: T.label),
      const SizedBox(height: 6),
      MapView(
        ranked: s.ladder?.dealers ?? rankDealers(dealers: dealers, partId: 'p-bearing', from: plantPos),
        highlightId: w?.ranked.dealer.id,
        route: tracking && w != null ? routeFor(w.ranked.dealer.pos, plantPos) : null,
        progress: s.progress,
        pitched: tracking,
        rings: !tracking,
        height: 380,
        cam: tracking && w != null ? fitRoute(routeFor(w.ranked.dealer.pos, plantPos)) : null,
      ),
      const SizedBox(height: 10),
      Text('Try it: tap "Simulate: line stops" on the Plant phone. Then claim the order as the dealer.', style: T.small),
    ]);
  }
}
