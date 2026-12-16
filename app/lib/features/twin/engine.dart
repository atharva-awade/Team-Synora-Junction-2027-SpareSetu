import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// A small 3D engine in plain Dart: boxes and cylinders, painter's algorithm.
/// Runs on web and Android with no plugin and no WebGL.
class V3 {
  final double x, y, z;
  const V3(this.x, this.y, this.z);
  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double k) => V3(x * k, y * k, z * k);
  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
}

class Face {
  final List<V3> pts;
  final Color color;
  final String? partId;
  final V3 solidCenter;
  const Face(this.pts, this.color, this.partId, this.solidCenter);
}

enum MachineState { healthy, worn, broken }

enum MachineKind { conveyor, pump, packer }

class SceneOpts {
  final MachineKind kind;
  final MachineState state;
  final String? failed; // part that is worn or broken
  final double t; // seconds, drives motion
  final bool exploded;
  final double swapT; // 0..1 new part sliding in after a rescue
  const SceneOpts(this.kind, this.state, this.failed, this.t, this.exploded, this.swapT);
}

List<Face> _box(V3 c, V3 s, Color col, String? id, {V3 off = const V3(0, 0, 0)}) {
  final h = s * 0.5;
  final cc = c + off;
  V3 p(double sx, double sy, double sz) => V3(cc.x + sx * h.x, cc.y + sy * h.y, cc.z + sz * h.z);
  final f = <List<V3>>[
    [p(-1, -1, 1), p(1, -1, 1), p(1, 1, 1), p(-1, 1, 1)],
    [p(-1, -1, -1), p(-1, 1, -1), p(1, 1, -1), p(1, -1, -1)],
    [p(-1, 1, -1), p(-1, 1, 1), p(1, 1, 1), p(1, 1, -1)],
    [p(-1, -1, -1), p(1, -1, -1), p(1, -1, 1), p(-1, -1, 1)],
    [p(1, -1, -1), p(1, 1, -1), p(1, 1, 1), p(1, -1, 1)],
    [p(-1, -1, -1), p(-1, -1, 1), p(-1, 1, 1), p(-1, 1, -1)],
  ];
  return [for (final q in f) Face(q, col, id, cc)];
}

/// Cylinder along z (or x). [spin] rotates a light stripe so rotation shows.
List<Face> _cyl(V3 c, double r, double len, Color col, String? id,
    {double spin = 0, int n = 12, V3 off = const V3(0, 0, 0), Color? stripe, bool alongX = false}) {
  final cc = c + off;
  final out = <Face>[];
  for (var i = 0; i < n; i++) {
    final a0 = 2 * pi * i / n + spin, a1 = 2 * pi * (i + 1) / n + spin;
    V3 q(double a, double l) => alongX
        ? V3(cc.x + l, cc.y + r * sin(a), cc.z + r * cos(a))
        : V3(cc.x + r * cos(a), cc.y + r * sin(a), cc.z + l);
    final color = (stripe != null && i == 0) ? stripe : col;
    out.add(Face([q(a0, -len / 2), q(a1, -len / 2), q(a1, len / 2), q(a0, len / 2)], color, id, cc));
  }
  return out;
}

class Scene {
  final List<Face> faces;
  final double speed;
  final bool downstreamStarved;
  const Scene(this.faces, this.speed, this.downstreamStarved);
}

const _frameCol = Color(0xFF8A9199);
const _darkCol = Color(0xFF3A4046);
const _motorCol = Color(0xFF2F6F9F);
const _metal = Color(0xFFB7BDC3);

double _speedOf(MachineState s) => switch (s) {
      MachineState.healthy => 1.0,
      MachineState.worn => 0.55,
      MachineState.broken => 0.0,
    };

Scene buildScene(SceneOpts o) => switch (o.kind) {
      MachineKind.conveyor => _conveyor(o),
      MachineKind.pump => _pump(o),
      MachineKind.packer => _packer(o),
    };

Color _badCol(SceneOpts o, String id, Color normal) {
  if (o.state == MachineState.healthy || o.failed != id) return normal;
  return o.state == MachineState.broken ? C.red : C.orange;
}

Scene _conveyor(SceneOpts o) {
  final f = <Face>[];
  final speed = _speedOf(o.state);
  final ex = o.exploded ? 1.0 : 0.0;
  final failed = o.failed ?? 'p-roller';
  bool bad(String id) => o.state != MachineState.healthy && failed == id;
  f.addAll(_box(const V3(0, 0.0, 0), const V3(7.2, 0.18, 1.6), _frameCol, null));
  for (final x in [-3.2, 0.0, 3.2]) {
    for (final z in [-0.7, 0.7]) {
      f.addAll(_box(V3(x, -0.6, z), const V3(0.16, 1.1, 0.16), _frameCol, null, off: V3(0, -0.5 * ex, 0)));
    }
  }
  const beltY = 0.55;
  f.addAll(_box(const V3(0, beltY, 0), const V3(6.8, 0.06, 1.3), _badCol(o, 'p-belt', _darkCol), 'p-belt',
      off: V3(0, 1.1 * ex, 0)));
  final phase = (o.t * speed * 1.2) % 1.0;
  for (var i = -4; i < 6; i++) {
    final x = -3.4 + (i + phase) * 0.9;
    if (x < -3.3 || x > 3.3) continue;
    f.addAll(_box(V3(x, beltY + 0.05, 0), const V3(0.1, 0.03, 1.2), const Color(0xFF6B737B), 'p-belt',
        off: V3(0, 1.1 * ex, 0)));
  }
  for (var i = 0; i < 7; i++) {
    final x = -3.0 + i;
    final isBad = i == 3 && (bad('p-roller') || bad('p-bearing'));
    final col = isBad ? (o.state == MachineState.broken ? C.red : C.orange) : _metal;
    final wobble = isBad && o.state == MachineState.worn ? sin(o.t * 18) * 0.04 : 0.0;
    // After a rescue the new roller slides down into place.
    final slide = (i == 3 && o.swapT < 1) ? (1 - o.swapT) * 1.6 : 0.0;
    final newCol = (i == 3 && o.swapT < 1) ? C.green : col;
    f.addAll(_cyl(V3(x, 0.28 + wobble + slide, 0), 0.13, 1.3, newCol, 'p-roller',
        spin: o.t * speed * 6 + i, n: 10, stripe: Colors.white, off: V3(0, -0.7 * ex, 0)));
    for (final z in [-0.72, 0.72]) {
      f.addAll(_box(V3(x, 0.28 + slide, z), const V3(0.26, 0.26, 0.14),
          (i == 3 && bad('p-bearing')) ? col : const Color(0xFF59616A), 'p-bearing',
          off: V3(0, -0.7 * ex, z * 0.8 * ex)));
    }
  }
  f.addAll(_box(const V3(-4.35, 0.25, 0), const V3(1.1, 0.75, 0.8), _motorCol, null, off: V3(-0.8 * ex, 0, 0)));
  f.addAll(_cyl(const V3(-3.55, 0.25, 0), 0.16, 0.5, _badCol(o, 'p-coupling', C.orange), 'p-coupling',
      spin: o.t * speed * 4, n: 8, off: V3(-0.4 * ex, 0.9 * ex, 0), stripe: Colors.white));
  f.addAll(_box(const V3(-3.5, 0.25, 0), const V3(0.5, 0.55, 0.6), _darkCol, null, off: V3(-0.1 * ex, 0, 0)));
  f.addAll(_cyl(const V3(-3.5, 0.25, 0.34), 0.12, 0.05, _badCol(o, 'p-seal', const Color(0xFFD9B44A)), 'p-seal',
      n: 10, off: V3(0, 0, 0.9 * ex)));
  f.addAll(_box(const V3(2.2, 0.55, 0.78), const V3(0.18, 0.18, 0.18), _badCol(o, 'p-sensor', C.yellow), 'p-sensor',
      off: V3(0, 0.6 * ex, 0.9 * ex)));
  f.addAll(_box(const V3(4.5, 0.4, 0), const V3(1.3, 1.1, 1.5),
      o.state == MachineState.broken ? const Color(0xFFB0B4B8) : C.green, null, off: V3(0.8 * ex, 0, 0)));
  return Scene(f, speed, o.state == MachineState.broken);
}

Scene _pump(SceneOpts o) {
  final f = <Face>[];
  final speed = _speedOf(o.state);
  final ex = o.exploded ? 1.0 : 0.0;
  f.addAll(_box(const V3(0.2, -0.2, 0), const V3(6.4, 0.22, 1.9), _frameCol, null));
  f.addAll(_cyl(const V3(-1.9, 0.75, 0), 0.72, 2.5, _motorCol, null, alongX: true, n: 14, off: V3(-0.9 * ex, 0, 0)));
  f.addAll(_cyl(const V3(-0.45, 0.75, 0), 0.26, 0.55, _badCol(o, 'pm-coupling', C.orange), 'pm-coupling',
      alongX: true, n: 8, spin: o.t * speed * 5, stripe: Colors.white, off: V3(-0.5 * ex, 0.9 * ex, 0)));
  f.addAll(_box(const V3(0.2, 0.75, 0), const V3(0.8, 0.7, 0.8), _badCol(o, 'pm-bearing', _darkCol), 'pm-bearing',
      off: V3(0, 0, 0.9 * ex)));
  f.addAll(_cyl(const V3(0.85, 0.75, 0), 0.36, 0.14, _badCol(o, 'pm-seal', const Color(0xFFD9B44A)), 'pm-seal',
      alongX: true, n: 10, off: V3(0.2 * ex, 0.9 * ex, 0)));
  // Casing
  f.addAll(_cyl(const V3(1.45, 0.75, 0), 0.95, 0.75, const Color(0xFF5E7F7A), null, n: 18, off: V3(0.6 * ex, 0, 0)));
  // Impeller visible as spinning disc on the front
  f.addAll(_cyl(const V3(1.45, 0.75, 0.42), 0.62, 0.06, _badCol(o, 'pm-impeller', const Color(0xFFD7DBDE)), 'pm-impeller',
      n: 10, spin: o.t * speed * 9, stripe: C.yellow, off: V3(0.6 * ex, 0, 0.9 * ex)));
  f.addAll(_cyl(const V3(2.7, 0.75, 0), 0.3, 1.4, _metal, null, alongX: true, n: 10, off: V3(1.1 * ex, 0, 0)));
  f.addAll(_box(const V3(1.45, 2.0, 0), const V3(0.55, 1.7, 0.55), _metal, null, off: V3(0.6 * ex, 0.4 * ex, 0)));
  f.addAll(_box(const V3(1.45, 2.95, 0.0), const V3(0.28, 0.22, 0.28), _badCol(o, 'pm-sensor', C.yellow), 'pm-sensor',
      off: V3(0.6 * ex, 1.2 * ex, 0)));
  return Scene(f, speed, o.state == MachineState.broken);
}

Scene _packer(SceneOpts o) {
  final f = <Face>[];
  final speed = _speedOf(o.state);
  final ex = o.exploded ? 1.0 : 0.0;
  final cyc = sin(o.t * 3 * speed) * 0.5 + 0.5; // jaws open and close
  f.addAll(_box(const V3(0, 0.1, 0), const V3(3.6, 1.6, 1.8), const Color(0xFF6E767E), null));
  f.addAll(_box(const V3(0.1, 2.3, -0.3), const V3(1.2, 3.2, 1.0), const Color(0xFFD9DCDF), null, off: V3(0, 0.3 * ex, -0.5 * ex)));
  f.addAll(_cyl(const V3(-1.3, 3.0, 0.5), 0.7, 0.5, _badCol(o, 'pk-film', _metal), 'pk-film',
      n: 16, spin: o.t * speed * 2, stripe: C.yellow, off: V3(-0.8 * ex, 0.6 * ex, 0.4 * ex)));
  final jaw = 0.62 - cyc * 0.18;
  f.addAll(_box(V3(0.1, 1.55, jaw), const V3(1.0, 0.28, 0.22), _badCol(o, 'pk-jaw', C.orange), 'pk-jaw',
      off: V3(0, 0, 0.9 * ex)));
  f.addAll(_box(V3(0.1, 1.55, -jaw - 0.05), const V3(1.0, 0.28, 0.22), _badCol(o, 'pk-jaw', C.orange), 'pk-jaw',
      off: V3(0, 0, -0.9 * ex)));
  f.addAll(_box(V3(0.1, 1.15 + (1 - cyc) * 0.1, 0), const V3(1.0, 0.07, 0.55), _badCol(o, 'pk-knife', const Color(0xFFD7DBDE)), 'pk-knife',
      off: V3(0, -0.6 * ex, 0)));
  f.addAll(_box(const V3(0.8, 2.4, 0.55), const V3(0.16, 0.16, 0.16), _badCol(o, 'pk-sensor', C.yellow), 'pk-sensor',
      off: V3(0.9 * ex, 0.3 * ex, 0)));
  f.addAll(_box(const V3(2.4, -0.35, 0), const V3(2.2, 0.15, 0.9), _darkCol, null, off: V3(0.8 * ex, 0, 0)));
  return Scene(f, speed, o.state == MachineState.broken);
}

class Camera {
  double yaw, pitch, zoom;
  Camera(this.yaw, this.pitch, [this.zoom = 1]);
}

class Projected {
  final Path path;
  final Color color;
  final String? partId;
  final double depth;
  final Offset center;
  Projected(this.path, this.color, this.partId, this.depth, this.center);
}

List<Projected> project(List<Face> faces, Camera cam, Size size, {double base = 1}) {
  final cy = cos(cam.yaw), sy = sin(cam.yaw);
  final cp = cos(cam.pitch), sp = sin(cam.pitch);
  V3 view(V3 p) {
    final x1 = p.x * cy + p.z * sy, z1 = -p.x * sy + p.z * cy;
    final y2 = p.y * cp - z1 * sp, z2 = p.y * sp + z1 * cp;
    return V3(x1, y2, z2);
  }

  const dist = 13.0;
  final scale = size.width / 9.5 * cam.zoom * base;
  Offset scr(V3 v) {
    final k = dist / (dist - v.z);
    return Offset(size.width / 2 + v.x * scale * k, size.height * 0.56 - v.y * scale * k);
  }

  const light = V3(0.35, 0.8, 0.5);
  final out = <Projected>[];
  for (final f in faces) {
    final v = f.pts.map(view).toList();
    final c = view(f.solidCenter);
    var n = (v[1] - v[0]).cross(v[2] - v[0]);
    final len = sqrt(n.dot(n));
    if (len == 0) continue;
    n = n * (1 / len);
    final fc = (v[0] + v[1] + v[2] + v[3]) * 0.25;
    if (n.dot(fc - c) < 0) n = n * -1;
    if (n.dot(const V3(0, 0, dist) - fc) <= 0) continue;
    final shade = (0.55 + 0.45 * n.dot(light)).clamp(0.35, 1.1);
    final col = Color.fromARGB(
      255,
      (f.color.red * shade).clamp(0, 255).round(),
      (f.color.green * shade).clamp(0, 255).round(),
      (f.color.blue * shade).clamp(0, 255).round(),
    );
    final path = Path();
    final first = scr(v[0]);
    path.moveTo(first.dx, first.dy);
    for (var i = 1; i < v.length; i++) {
      final p = scr(v[i]);
      path.lineTo(p.dx, p.dy);
    }
    path.close();
    out.add(Projected(path, col, f.partId, fc.z, scr(fc)));
  }
  out.sort((a, b) => a.depth.compareTo(b.depth));
  return out;
}
