import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/seed.dart';
import '../../state/rescue.dart';
import '../../widgets/ui.dart';
import 'engine.dart';
import 'twin_view.dart';

final twinProvider = Provider<TwinController>((ref) => TwinController());

/// Keeps the twin in step with the rescue: breaks when the line halts,
/// and plays the part swap when the line restarts.
void syncTwin(TwinController tc, RescueState? prev, RescueState next) {
  if (next.part != null && next.halted) {
    if (tc.state != MachineState.broken || tc.failed != next.part!.id) {
      final m = machines.firstWhere((m) => m.$1 == next.part!.machineId);
      tc.kind = switch (m.$1) {
        'pump-p1' => MachineKind.pump,
        'pack-k1' => MachineKind.packer,
        _ => MachineKind.conveyor,
      };
      tc.setMachine(MachineState.broken, part: next.part!.id);
    }
  } else if (next.halted && next.part == null && tc.state == MachineState.healthy) {
    tc.setMachine(MachineState.broken, part: tc.kind == MachineKind.conveyor ? 'p-roller' : tc.failed);
  } else if (!next.halted && prev != null && prev.halted && next.phase == Phase.delivered) {
    tc.setMachine(MachineState.healthy);
    tc.startSwap();
  }
}

class TwinScreen extends ConsumerStatefulWidget {
  final VoidCallback goRescue;
  const TwinScreen({super.key, required this.goRescue});
  @override
  ConsumerState<TwinScreen> createState() => _TwinScreenState();
}

class _TwinScreenState extends ConsumerState<TwinScreen> {
  @override
  Widget build(BuildContext context) {
    final tc = ref.watch(twinProvider);
    return ListenableBuilder(
      listenable: tc,
      builder: (context, _) {
        final sel = tc.selected;
        final names = {
          MachineKind.conveyor: 'Packing conveyor C2',
          MachineKind.pump: 'Process pump P1',
          MachineKind.packer: 'Pouch packer K1',
        };
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text(names[tc.kind]!, style: T.h1),
          Text('Drag to turn · scroll or pinch to zoom · tap a part · right-click or hold a part to break it', style: T.small),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final k in MachineKind.values)
              SmallButton(switch (k) { MachineKind.conveyor => 'Conveyor', MachineKind.pump => 'Pump', MachineKind.packer => 'Packer' },
                  active: tc.kind == k, onTap: () => tc.setKind(k)),
          ]),
          const SizedBox(height: 10),
          Panel(
            padding: EdgeInsets.zero,
            child: Stack(children: [
              ClipRRect(borderRadius: BorderRadius.circular(rBig), child: TwinView(controller: tc, height: 300)),
              Positioned(
                right: 8, top: 8,
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: C.graphite),
                  icon: Icon(Icons.fullscreen, color: C.surface, size: 20),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FullTwin(controller: tc))),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            SmallButton('Healthy', active: tc.state == MachineState.healthy, onTap: () => tc.setMachine(MachineState.healthy)),
            SmallButton('Worn', active: tc.state == MachineState.worn, onTap: () => tc.setMachine(MachineState.worn, part: tc.failed ?? _defaultPart(tc.kind))),
            SmallButton('Broken', active: tc.state == MachineState.broken, onTap: () => tc.setMachine(MachineState.broken, part: tc.failed ?? _defaultPart(tc.kind))),
            SmallButton('Exploded', icon: Icons.open_with, active: tc.exploded, onTap: tc.toggleExploded),
            SmallButton('X-ray', icon: Icons.filter_center_focus, active: tc.xray, onTap: tc.toggleXray),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final v in ['Iso', 'Front', 'Top', 'Side']) SmallButton(v, onTap: () => tc.preset(v)),
          ]),
          const SizedBox(height: 12),
          _Consequence(tc: tc),
          const SizedBox(height: 10),
          if (sel != null) _PartCard(partId: sel, goRescue: widget.goRescue),
        ]);
      },
    );
  }

  String _defaultPart(MachineKind k) => switch (k) {
        MachineKind.conveyor => 'p-roller',
        MachineKind.pump => 'pm-impeller',
        MachineKind.packer => 'pk-jaw',
      };
}

class _Consequence extends StatelessWidget {
  final TwinController tc;
  const _Consequence({required this.tc});
  @override
  Widget build(BuildContext context) {
    final name = tc.failed == null ? 'a part' : partLabel(tc.failed!);
    final downstream = switch (tc.kind) {
      MachineKind.conveyor => 'Palletiser P3 starves in about 2 minutes',
      MachineKind.pump => 'The filling line loses its feed in about 3 minutes',
      MachineKind.packer => 'The carton line downstream runs out of pouches in about 4 minutes',
    };
    if (tc.state == MachineState.broken) {
      return Panel(
        border: C.red,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('CONSEQUENCE', style: T.label.copyWith(color: C.red)),
          const SizedBox(height: 4),
          Text('$name has failed. The machine stops now. $downstream.', style: T.body),
        ]),
      );
    }
    if (tc.state == MachineState.worn) {
      return Panel(
        border: C.orange,
        child: Text('$name shows wear. At current hours the forecast says it fails in about 9 days. Order a replacement now.', style: T.body),
      );
    }
    return Panel(child: Text('All parts healthy. Try holding a part to break it.', style: T.body));
  }
}

class _PartCard extends ConsumerWidget {
  final String partId;
  final VoidCallback goRescue;
  const _PartCard({required this.partId, required this.goRescue});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = partById(partId);
    final onShelf = shelf.firstWhere((s) => s.partId == partId).qty;
    final c = ref.read(rescueProvider.notifier);
    final phase = ref.watch(rescueProvider).phase;
    return Panel(
      border: C.yellow,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(p.name, style: T.h2),
        Text(p.spec, style: T.small),
        const SizedBox(height: 6),
        Text('${rupees(p.price)} · on our shelf: $onShelf', style: T.body),
        const SizedBox(height: 10),
        SmallButton('Part missing? Start rescue', icon: Icons.support, onTap: () {
          if (phase == Phase.running || phase == Phase.delivered) {
            c.reset();
            c.haltLine();
          }
          c.pickPart(p);
          goRescue();
        }),
      ]),
    );
  }
}

class FullTwin extends StatelessWidget {
  final TwinController controller;
  const FullTwin({super.key, required this.controller});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.concrete,
        body: SafeArea(
          child: Stack(children: [
            Center(child: TwinView(controller: controller, height: MediaQuery.of(context).size.height * 0.8)),
            Positioned(
              left: 12, top: 8,
              child: IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: C.graphite),
                icon: Icon(Icons.close, color: C.surface),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned(
              left: 12, right: 12, bottom: 12,
              child: ListenableBuilder(
                listenable: controller,
                builder: (_, __) => Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                  SmallButton('Healthy', active: controller.state == MachineState.healthy, onTap: () => controller.setMachine(MachineState.healthy)),
                  SmallButton('Worn', active: controller.state == MachineState.worn, onTap: () => controller.setMachine(MachineState.worn, part: controller.failed ?? 'p-roller')),
                  SmallButton('Broken', active: controller.state == MachineState.broken, onTap: () => controller.setMachine(MachineState.broken, part: controller.failed ?? 'p-roller')),
                  SmallButton('Exploded', active: controller.exploded, onTap: controller.toggleExploded),
                  SmallButton('X-ray', active: controller.xray, onTap: controller.toggleXray),
                ]),
              ),
            ),
          ]),
        ),
      );
}
