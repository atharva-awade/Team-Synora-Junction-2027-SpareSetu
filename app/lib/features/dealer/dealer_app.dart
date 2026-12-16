import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/seed.dart';
import '../../state/rescue.dart';
import '../../widgets/ui.dart';

/// Rescue commission: 4% of the order, capped at ₹500.
double commission(double order) => (order * 0.04).clamp(0, 500).toDouble();

class DealerApp extends ConsumerWidget {
  final String dealerId;
  const DealerApp({super.key, this.dealerId = 'd-1'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(rescueProvider);
    final me = dealers.firstWhere((d) => d.id == dealerId);
    return Container(
      color: C.concrete,
      child: Column(children: [
        Container(
          color: C.surface,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Row(children: [
            Icon(Icons.store, color: C.graphite),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(me.name, style: T.h2),
                Text('${me.area} · Dealer', style: T.small),
              ]),
            ),
            const DemoBadge(),
          ]),
        ),
        Container(height: 1.2, color: C.line),
        Expanded(
          child: ListView(padding: const EdgeInsets.all(16), children: [
            _Request(s: s, me: me),
            const SizedBox(height: 14),
            Text('MY STOCK', style: T.label),
            const SizedBox(height: 6),
            for (final it in me.stock)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    Expanded(child: Text(partById(it.partId).name, style: T.body)),
                    Text(rupees(it.price), style: T.small),
                    const SizedBox(width: 12),
                    Text('${it.qty}', style: T.h2),
                  ]),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _Request extends ConsumerWidget {
  final RescueState s;
  final dynamic me;
  const _Request({required this.s, required this.me});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (s.phase) {
      case Phase.running:
      case Phase.halted:
      case Phase.ladder:
        return Panel(
          child: Row(children: [
            Icon(Icons.notifications_none, color: C.steel),
            const SizedBox(width: 10),
            Expanded(child: Text('No open rescue requests. You will see one here the moment a plant needs a part you stock.', style: T.small)),
          ]),
        );
      case Phase.auction:
        final part = s.part!;
        final mine = s.ladder!.dealers.where((r) => r.dealer.id == me.id).toList();
        if (mine.isEmpty) {
          return Panel(child: Text('Request for ${part.name}. You do not stock it.', style: T.body));
        }
        final r = mine.first;
        return Panel(
          border: C.yellow,
          color: const Color(0xFFFFF7DC),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('RESCUE REQUEST', style: T.label.copyWith(color: C.red)),
              const Spacer(),
              const Tag('Urgent', color: C.red, filled: true),
            ]),
            const SizedBox(height: 6),
            Text(part.name, style: T.h1),
            Text('$plantName, $plantArea · ${r.km.toStringAsFixed(1)} km', style: T.small),
            const SizedBox(height: 6),
            Text('Line stopped. Your price ${rupees(r.stock.price)}, you earn it all less ${rupees(commission(r.stock.price))} fee.', style: T.body),
            const SizedBox(height: 12),
            ActionRail(
              label: 'I have it: send photo',
              icon: Icons.photo_camera,
              onTap: () => ref.read(rescueProvider.notifier).dealerClaim(me.id),
            ),
          ]),
        );
      case Phase.tracking:
        final w = s.winner!;
        final won = w.ranked.dealer.id == me.id;
        return Panel(
          border: won ? C.green : C.line,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(won ? 'YOU WON THE ORDER' : 'ORDER WENT TO ANOTHER DEALER', style: T.label.copyWith(color: won ? C.green : C.steel)),
            const SizedBox(height: 4),
            Text(won ? 'Hand the part to the rider' : 'Won by ${w.ranked.dealer.name}', style: T.h2),
            if (won) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: s.progress, minHeight: 8, backgroundColor: C.line,
                  valueColor: const AlwaysStoppedAnimation(C.yellow)),
              const SizedBox(height: 6),
              Text('Delivery is on the way to the plant.', style: T.small),
            ],
          ]),
        );
      case Phase.handover:
        final won = s.winner!.ranked.dealer.id == me.id;
        return Panel(
          border: won ? C.green : C.line,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(won ? 'RIDER AT THE PLANT GATE' : 'DELIVERY BY ANOTHER DEALER', style: T.label.copyWith(color: won ? C.green : C.steel)),
            const SizedBox(height: 4),
            Text(won ? 'Waiting for the engineer to confirm the OTP' : 'Won by ${s.winner!.ranked.dealer.name}', style: T.h2),
          ]),
        );
      case Phase.delivered:
        final inc = s.history.first;
        final mineWon = inc.dealer == me.name;
        final price = s.winner?.ranked.stock.price ?? 0;
        return Panel(
          border: mineWon ? C.green : C.line,
          child: mineWon
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('DELIVERED', style: T.label.copyWith(color: C.green)),
                  Text('You earn ${rupees(price - commission(price))}', style: T.h1),
                  Text('Order ${rupees(price)} less ${rupees(commission(price))} rescue fee. Paid by UPI.', style: T.small),
                ])
              : Text('Last rescue went to ${inc.dealer}.', style: T.body),
        );
    }
  }
}
