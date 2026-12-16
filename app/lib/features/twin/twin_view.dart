import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../core/theme.dart';
import '../../data/seed.dart';
import 'engine.dart';

class TwinController extends ChangeNotifier {
  MachineState state = MachineState.healthy;
  bool exploded = false;
  bool xray = false;
  String? selected;
  void setMachine(MachineState s) {
    state = s;
    notifyListeners();
  }

  void toggleExploded() {
    exploded = !exploded;
    notifyListeners();
  }

  void toggleXray() {
    xray = !xray;
    notifyListeners();
  }

  void select(String? id) {
    selected = id;
    notifyListeners();
  }
}

/// Drag to orbit, tap a part to select it.
class TwinView extends StatefulWidget {
  final TwinController controller;
  final double height;
  const TwinView({super.key, required this.controller, this.height = 280});
  @override
  State<TwinView> createState() => _TwinViewState();
}

class _TwinViewState extends State<TwinView> with SingleTickerProviderStateMixin {
  final cam = Camera(-0.55, 0.42);
  late final Ticker _ticker;
  double t = 0;
  List<Projected> last = [];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) {
      if (mounted) setState(() => t = d.inMicroseconds / 1e6);
    })..start();
    widget.controller.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return LayoutBuilder(builder: (context, box) {
      final size = Size(box.maxWidth, widget.height);
      final scene = buildConveyor(SceneOpts(c.state, t, c.exploded, c.xray, c.selected));
      last = project(scene.faces, cam, size, zoom: c.exploded ? 0.82 : 1.05);
      return GestureDetector(
        onPanUpdate: (d) {
          cam.yaw += d.delta.dx * 0.01;
          cam.pitch = (cam.pitch + d.delta.dy * 0.008).clamp(0.05, 1.3);
        },
        onTapUp: (d) {
          String? hit;
          for (final p in last.reversed) {
            if (p.partId != null && p.path.contains(d.localPosition)) {
              hit = p.partId;
              break;
            }
          }
          c.select(hit);
        },
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: CustomPaint(
            painter: _TwinPainter(last, c.selected, c.xray, c.state == MachineState.broken),
          ),
        ),
      );
    });
  }
}

class _TwinPainter extends CustomPainter {
  final List<Projected> faces;
  final String? selected;
  final bool xray, broken;
  _TwinPainter(this.faces, this.selected, this.xray, this.broken);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, size.height * 0.78, size.width, size.height * 0.22),
        Paint()..color = const Color(0xFFDADCD7));
    for (final p in faces) {
      final isSel = selected != null && p.partId == selected;
      final dim = selected != null && !isSel && p.partId != null;
      final fill = Paint()
        ..style = PaintingStyle.fill
        ..color = xray && p.partId == null
            ? p.color.withOpacity(0.12)
            : (dim ? p.color.withOpacity(0.35) : p.color);
      canvas.drawPath(p.path, fill);
      final edge = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSel ? 2.4 : 0.6
        ..color = isSel ? C.yellow : (xray ? C.steel : Colors.black26);
      canvas.drawPath(p.path, edge);
    }
    if (broken) {
      final tp = TextPainter(
        text: TextSpan(text: 'LINE HALTED', style: T.label.copyWith(color: C.red)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width - tp.width - 12, 10));
    }
  }

  @override
  bool shouldRepaint(covariant _TwinPainter old) => true;
}

String partLabel(String id) {
  try {
    return partById(id).name;
  } catch (_) {
    return id;
  }
}
