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
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text('Packing conveyor C2', style: T.h1),
          Text('Drag to turn it. Tap a part.', style: T.small),
          const SizedBox(height: 10),
          Panel(
            padding: EdgeInsets.zero,
            child: Stack(children: [
              ClipRRect(borderRadius: BorderRadius.circular(rBig), child: TwinView(controller: tc, height: 290)),
              Positioned(
                right: 8, top: 8,
                child: IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: C.graphite),
                  icon: Icon(Icons.fullscreen, color: C.surface, size: 20),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => FullTwin(controller: tc)),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            SmallButton('Healthy', active: tc.state == MachineState.healthy, onTap: () => tc.setMachine(MachineState.healthy)),
            SmallButton('Worn', active: tc.state == MachineState.worn, onTap: () => tc.setMachine(MachineState.worn)),
            SmallButton('Broken', active: tc.state == MachineState.broken, onTap: () => tc.setMachine(MachineState.broken)),
            SmallButton('Exploded', icon: Icons.open_with, active: tc.exploded, onTap: tc.toggleExploded),
            SmallButton('X-ray', icon: Icons.filter_center_focus, active: tc.xray, onTap: tc.toggleXray),
          ]),
          const SizedBox(height: 12),
          if (tc.state == MachineState.broken)
            Panel(
              border: C.red,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('CONSEQUENCE', style: T.label.copyWith(color: C.red)),
                const SizedBox(height: 4),
                Text('Idler roller 4 has seized. C2 stops now. Palletiser P3 starves in about 2 minutes. Lost output ${rupees(8200)} per hour.',
                    style: T.body),
              ]),
            )
          else if (tc.state == MachineState.worn)
            Panel(
              border: C.orange,
              child: Text('Idler roller 4 shows wear. At current hours the forecast says it fails in about 9 days. Order a replacement now.',
                  style: T.body),
            )
          else
            Panel(child: Text('All parts healthy. Belt runs at full speed.', style: T.body)),
          const SizedBox(height: 10),
          if (sel != null) _PartCard(partId: sel, goRescue: widget.goRescue),
        ]);
      },
    );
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
                  SmallButton('Worn', active: controller.state == MachineState.worn, onTap: () => controller.setMachine(MachineState.worn)),
                  SmallButton('Broken', active: controller.state == MachineState.broken, onTap: () => controller.setMachine(MachineState.broken)),
                  SmallButton('Exploded', active: controller.exploded, onTap: controller.toggleExploded),
                  SmallButton('X-ray', active: controller.xray, onTap: controller.toggleXray),
                ]),
              ),
            ),
          ]),
        ),
      );
}
