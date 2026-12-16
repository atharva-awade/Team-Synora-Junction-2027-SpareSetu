import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/seed.dart';
import '../../domain/downtime.dart';
import '../../domain/ladder.dart';
import '../../state/rescue.dart';
import '../../widgets/ui.dart';
import '../track/map_view.dart';

class RescueScreen extends ConsumerWidget {
  final VoidCallback goHome;
  const RescueScreen({super.key, required this.goHome});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(rescueProvider);
    final c = ref.read(rescueProvider.notifier);
    final lx = ref.watch(lxProvider);
    final halted = s.halted;
    return Column(children: [
      StatusBar(
        halted: halted,
        title: s.line.name,
        subtitle: halted ? 'Stopped ${clock(s.downtime)} · ${rupees(s.cost)} lost' : 'Running',
      ),
      Expanded(child: switch (s.phase) {
        Phase.running => _Idle(onHalt: () => c.haltLine()),
        Phase.halted => _PickPart(onPick: c.pickPart, lx: lx),
        Phase.ladder => _Ladder(s: s, onUse: c.resolveLocally),
        Phase.auction => _Auction(s: s),
        Phase.tracking => _Tracking(s: s),
        Phase.handover => _Handover(s: s, onConfirm: c.confirmHandover),
        Phase.delivered => _Done(s: s, goHome: goHome, lx: lx),
      }),
    ]);
  }
}

class _Idle extends StatelessWidget {
  final VoidCallback onHalt;
  const _Idle({required this.onHalt});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.check_circle, size: 56, color: C.green),
          const SizedBox(height: 12),
          Text('No rescue running', style: T.h2),
          const SizedBox(height: 4),
          Text('When a line stops for a missing part, start here.', style: T.small, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          ActionRail(label: 'Simulate: line stops', color: C.surface, onTap: onHalt),
        ]),
      );
}

class _PickPart extends StatelessWidget {
  final void Function(Part) onPick;
  final Lx lx;
  const _PickPart({required this.onPick, required this.lx});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(lx.t('pick_part'), style: T.h1),
        const SizedBox(height: 4),
        Text('Tap the part. Or pick it on the 3D twin.', style: T.small),
        const SizedBox(height: 12),
        for (final m in machines) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 6),
            child: Text(m.$2.toUpperCase(), style: T.label),
          ),
          for (final p in partsOf(m.$1))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(rBig),
              onTap: () => onPick(p),
              child: Panel(
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.name, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                      Text(p.spec, style: T.small),
                    ]),
                  ),
                  Text(rupees(p.price), style: T.body),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, size: 18),
                ]),
              ),
            ),
          ),
        ],
      ]);
}

class _Ladder extends StatelessWidget {
  final RescueState s;
  final VoidCallback onUse;
  const _Ladder({required this.s, required this.onUse});
  @override
  Widget build(BuildContext context) {
    final plan = s.ladder!;
    final steps = <(Rung, String)>[
      (Rung.shelf, plan.rung == Rung.shelf ? plan.detail : 'Not on our shelf'),
      (Rung.neighbour, plan.rung == Rung.neighbour ? plan.detail : 'No neighbour has it'),
      (Rung.dealer, plan.rung == Rung.dealer ? plan.detail : 'Searching dealers'),
    ];
    final found = switch (plan.rung) { Rung.shelf => 0, Rung.neighbour => 1, _ => 2 };
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(s.part!.name, style: T.h1),
      Text('Rescue Ladder: trying each rung in order', style: T.small),
      const SizedBox(height: 14),
      for (var i = 0; i < steps.length; i++)
        AnimatedOpacity(
          duration: dMid,
          opacity: i < s.ladderStep ? 1 : 0.25,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              border: (i < s.ladderStep && i == found) ? C.green : C.line,
              child: Row(children: [
                Icon(
                  i >= s.ladderStep
                      ? Icons.autorenew
                      : (i == found ? Icons.check_circle : Icons.cancel),
                  color: i >= s.ladderStep ? C.steel : (i == found ? C.green : C.steel),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(steps[i].$1.title, style: T.body.copyWith(fontWeight: FontWeight.w800)),
                    Text(i < s.ladderStep ? steps[i].$2 : 'Waiting', style: T.small),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      if (plan.rung != Rung.dealer && s.ladderStep >= found + 1) ...[
        const SizedBox(height: 8),
        ActionRail(
            label: plan.rung == Rung.shelf ? 'Take from shelf' : 'Ask ${plan.neighbour!.name}',
            onTap: onUse),
      ],
    ]);
  }
}

class _Auction extends StatelessWidget {
  final RescueState s;
  const _Auction({required this.s});
  @override
  Widget build(BuildContext context) {
    final ranked = s.ladder!.dealers;
    final shown = s.offers.take(s.offersShown).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Rescue auction', style: T.h1),
      Text('${ranked.length} dealers asked: who has ${s.part!.name} in hand?', style: T.small),
      const SizedBox(height: 10),
      MapView(ranked: ranked, height: 230),
      const SizedBox(height: 12),
      Row(children: [Text('REPLIES', style: T.label), const Spacer(), const DemoBadge()]),
      const SizedBox(height: 6),
      for (final o in shown)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Panel(
            border: o.accepted ? C.green : C.line,
            child: Row(children: [
              Icon(o.accepted ? Icons.photo_camera : Icons.block,
                  color: o.accepted ? C.green : C.steel),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.ranked.dealer.name, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    o.accepted
                        ? 'Has it. Photo sent · ${rupees(o.ranked.stock.price)} · ${mins(o.ranked.etaMin)} away'
                        : 'Declined or no answer',
                    style: T.small,
                  ),
                ]),
              ),
              Text('${o.replySeconds}s', style: T.small),
            ]),
          ),
        ),
      if (shown.length < s.offers.length)
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text('Waiting for more replies…', style: T.small),
        ),
    ]);
  }
}

class _Tracking extends StatelessWidget {
  final RescueState s;
  const _Tracking({required this.s});
  @override
  Widget build(BuildContext context) {
    final w = s.winner!;
    final d = w.ranked.dealer;
    final route = routeFor(d.pos, plantPos);
    final left = (w.ranked.etaMin * (1 - s.progress));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('On the way', style: T.h1),
      Text('${d.name}, ${d.area}', style: T.small),
      const SizedBox(height: 10),
      MapView(
        ranked: s.ladder!.dealers, highlightId: d.id, route: route,
        progress: s.progress, pitched: true, height: 300, rings: false, cam: fitRoute(route)),
      const SizedBox(height: 12),
      Panel(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('ARRIVES IN', style: T.label),
              Text(mins(left), style: T.h1),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('Part price', style: T.label),
            Text(rupees(w.ranked.stock.price), style: T.h2),
          ]),
        ]),
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(rSmall),
        child: LinearProgressIndicator(
          value: s.progress, minHeight: 10, backgroundColor: C.line,
          valueColor: const AlwaysStoppedAnimation(C.yellow)),
      ),
    ]);
  }
}

class _Handover extends StatelessWidget {
  final RescueState s;
  final VoidCallback onConfirm;
  const _Handover({required this.s, required this.onConfirm});
  @override
  Widget build(BuildContext context) {
    final d = s.winner!.ranked.dealer;
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text('Rider at the gate', style: T.h1),
          Text('${s.part!.name} from ${d.name}', style: T.small),
          const SizedBox(height: 14),
          Panel(
            border: C.yellow,
            color: const Color(0xFFFFF7DC),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('GATE OTP', style: T.label),
              const SizedBox(height: 4),
              Text(s.otp.split('').join(' '), style: T.mono(44)),
              const SizedBox(height: 6),
              Text('The rider shows this code. Confirm it, then the part goes to the line.', style: T.small),
            ]),
          ),
          const SizedBox(height: 10),
          Panel(
            child: Row(children: [
              Icon(Icons.inventory_2, color: C.steel),
              const SizedBox(width: 10),
              Expanded(child: Text('Part photo matches the dealer photo from the auction.', style: T.body)),
              Icon(Icons.check_circle, color: C.green),
            ]),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: ActionRail(label: 'Confirm OTP and fit part', onTap: onConfirm),
      ),
    ]);
  }
}

class _Done extends StatelessWidget {
  final RescueState s;
  final VoidCallback goHome;
  final Lx lx;
  const _Done({required this.s, required this.goHome, required this.lx});
  @override
  Widget build(BuildContext context) {
    final inc = s.history.first;
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            Icon(Icons.check_circle, color: C.green, size: 32),
            const SizedBox(width: 8),
            Text('Part delivered. Line is back up.', style: T.h2),
          ]),
          const SizedBox(height: 14),
          Panel(
            border: C.green,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(lx.t('saved').toUpperCase(), style: T.label),
              Text(rupees(inc.saved), style: T.big.copyWith(color: C.green)),
              const SizedBox(height: 6),
              Text('Down ${clock(inc.downtime)}, cost ${rupees(inc.cost)}. A phone-call rescue is assumed to take ${baselineHours.round()} hours.',
                  style: T.small),
            ]),
          ),
          const SizedBox(height: 10),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('INCIDENT RECORD', style: T.label),
              const SizedBox(height: 6),
              _row('Line', inc.line),
              _row('Part', inc.part),
              _row('Source', inc.dealer),
              _row('Downtime', clock(inc.downtime)),
            ]),
          ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: ActionRail(label: lx.t('back_home'), onTap: goHome),
      ),
    ]);
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          SizedBox(width: 90, child: Text(k, style: T.small)),
          Expanded(child: Text(v, style: T.body)),
        ]),
      );
}
