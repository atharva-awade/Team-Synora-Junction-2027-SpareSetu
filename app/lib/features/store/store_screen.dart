import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/seed.dart';
import '../../widgets/ui.dart';

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key});
  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  bool counted = false;
  bool counting = false;
  final expected = 24;
  final found = 22;

  Future<void> _count() async {
    setState(() => counting = true);
    await Future.delayed(const Duration(milliseconds: 1400));
    if (mounted) setState(() {
      counting = false;
      counted = true;
    });
  }

  String get draft {
    final low = shelf.where((s) => s.qty < s.minQty).toList();
    final lines = low.map((s) {
      final p = partById(s.partId);
      return '- ${p.name}: ${s.minQty * 2 - s.qty} pcs';
    }).join('\n');
    return 'Namaste Gupta ji, order from $plantName ($plantArea):\n$lines\nPlease confirm price and delivery time. Thanks.';
  }

  @override
  Widget build(BuildContext context) {
    final lx = ref.watch(lxProvider);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [Expanded(child: Text('Store', style: T.h1)), const DemoBadge()]),
      Text('Shelf levels, photo count and reorder drafts', style: T.small),
      const SizedBox(height: 12),
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('COUNT FROM PHOTO', style: T.label),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(rSmall),
            child: Container(
              height: 150,
              color: const Color(0xFFD8DAD5),
              child: CustomPaint(
                painter: _CountPainter(counted),
                size: Size.infinite,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (counted)
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Counted $found of $expected on the PO', style: T.h2),
                  Text('Short shipment: ${expected - found} pcs. Logged and sent to the supplier.',
                      style: T.small.copyWith(color: C.orange)),
                ]),
              ),
              const Tag('Short', color: C.orange, filled: true),
            ])
          else
            Text(
              'Point the camera at a crate of 6205-2RS bearings. In live mode Gemini counts and plain code checks the total against the purchase order. Demo shows a sample.',
              style: T.small,
            ),
          const SizedBox(height: 10),
          SmallButton(counting ? 'Counting…' : lx.t('count_photo'),
              icon: Icons.photo_camera, onTap: counting ? null : _count),
        ]),
      ),
      const SizedBox(height: 14),
      Text('SHELF', style: T.label),
      const SizedBox(height: 6),
      for (final s in shelf)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Panel(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: s.qty < s.minQty ? C.orange : C.line,
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(partById(s.partId).name, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                  Text('Bin ${s.bin} · min ${s.minQty}', style: T.small),
                ]),
              ),
              if (s.qty < s.minQty) const Padding(padding: EdgeInsets.only(right: 8), child: Tag('Low', color: C.orange)),
              Text('${s.qty}', style: T.h2),
            ]),
          ),
        ),
      const SizedBox(height: 6),
      Panel(
        color: const Color(0xFFFFF7DC),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('REORDER DRAFT', style: T.label),
          const SizedBox(height: 6),
          Text(draft, style: T.body),
          const SizedBox(height: 10),
          SmallButton('Copy for WhatsApp', icon: Icons.chat, onTap: () {
            Clipboard.setData(ClipboardData(text: draft));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied')));
          }),
          const SizedBox(height: 4),
          Text('Total about ${rupees(shelf.where((s) => s.qty < s.minQty).fold<double>(0, (a, s) => a + partById(s.partId).price * (s.minQty * 2 - s.qty)))}',
              style: T.small),
        ]),
      ),
    ]);
  }
}

class _CountPainter extends CustomPainter {
  final bool counted;
  _CountPainter(this.counted);
  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(3);
    const cols = 8, rows = 3;
    final cw = size.width / (cols + 1), ch = size.height / (rows + 1);
    var n = 0;
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        n++;
        if (n > 24) break;
        final c = Offset((x + 1) * cw + r.nextDouble() * 4, (y + 1) * ch + r.nextDouble() * 4);
        final missing = n == 7 || n == 18; // two detections the model missed
        canvas.drawCircle(c, min(cw, ch) * 0.36, Paint()..color = const Color(0xFF6D757D));
        canvas.drawCircle(c, min(cw, ch) * 0.16, Paint()..color = const Color(0xFFD8DAD5));
        if (counted && !missing) {
          canvas.drawRect(Rect.fromCenter(center: c, width: cw * 0.8, height: ch * 0.8),
              Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = C.green);
        } else if (counted && missing) {
          canvas.drawRect(Rect.fromCenter(center: c, width: cw * 0.8, height: ch * 0.8),
              Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = C.red);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CountPainter old) => old.counted != counted;
}
