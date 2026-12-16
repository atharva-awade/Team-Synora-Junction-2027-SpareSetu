import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Hazard stripes. Shown only when a line is halted.
class HazardStripe extends StatelessWidget {
  final double height;
  const HazardStripe({super.key, this.height = 10});
  @override
  Widget build(BuildContext context) =>
      SizedBox(height: height, width: double.infinity, child: CustomPaint(painter: _Hazard()));
}

class _Hazard extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = C.yellow);
    final p = Paint()..color = C.graphite;
    const w = 14.0;
    for (double x = -size.height; x < size.width + size.height; x += w * 2) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + w, size.height)
        ..lineTo(x + w + size.height, 0)
        ..lineTo(x + size.height, 0)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? border;
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.color, this.border});
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? C.surface,
          borderRadius: BorderRadius.circular(rBig),
          border: Border.all(color: border ?? C.line, width: 1.2),
        ),
        child: child,
      );
}

class Tag extends StatelessWidget {
  final String text;
  final Color color;
  final bool filled;
  const Tag(this.text, {super.key, this.color = C.steel, this.filled = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: filled ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(rSmall),
          border: Border.all(color: color, width: 1.2),
        ),
        child: Text(text.toUpperCase(),
            style: T.label.copyWith(color: filled ? Colors.white : color, fontSize: 11)),
      );
}

class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});
  @override
  Widget build(BuildContext context) => const Tag('Demo data', color: C.steel);
}

/// The yellow floor-tape action rail. Every screen has one primary action.
class ActionRail extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  const ActionRail({super.key, required this.label, this.icon, this.onTap,
      this.color = C.yellow, this.textColor = C.graphite});
  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Material(
      color: enabled ? color : C.line,
      borderRadius: BorderRadius.circular(rSmall),
      child: InkWell(
        borderRadius: BorderRadius.circular(rSmall),
        onTap: onTap,
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(rSmall),
            border: Border.all(color: C.graphite, width: 2),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 22, color: textColor), const SizedBox(width: 8)],
            Text(label, style: T.btn.copyWith(color: enabled ? textColor : C.steel)),
          ]),
        ),
      ),
    );
  }
}

class SmallButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool active;
  const SmallButton(this.label, {super.key, this.icon, this.onTap, this.active = false});
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(rSmall),
        onTap: onTap,
        child: AnimatedContainer(
          duration: dFast,
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: active ? C.graphite : C.surface,
            borderRadius: BorderRadius.circular(rSmall),
            border: Border.all(color: C.graphite, width: 1.4),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 18, color: active ? C.surface : C.graphite), const SizedBox(width: 6)],
            Text(label, style: T.body.copyWith(fontWeight: FontWeight.w700, color: active ? C.surface : C.graphite)),
          ]),
        ),
      );
}

/// Header strip with a status colour.
class StatusBar extends StatelessWidget {
  final bool halted;
  final String title;
  final String subtitle;
  const StatusBar({super.key, required this.halted, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) {
    final col = halted ? C.red : C.green;
    return Column(children: [
      if (halted) const HazardStripe(),
      Container(
        color: C.surface,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: col, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: T.h2),
              Text(subtitle, style: T.small),
            ]),
          ),
          Tag(halted ? 'Halted' : 'Running', color: col, filled: true),
        ]),
      ),
      Container(height: 1.2, color: C.line),
    ]);
  }
}

