import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// A tiny 3D engine in plain Dart: boxes and cylinders, painter's algorithm.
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

class SceneOpts {
  final MachineState state;
  final double t; // seconds, drives motion
  final bool exploded;
  final bool xray;
  final String? selected;
  const SceneOpts(this.state, this.t, this.exploded, this.xray, this.selected);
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

/// Cylinder along z. [spin] rotates a light stripe so rotation is visible.
List<Face> _cyl(V3 c, double r, double len, Color col, String? id,
    {double spin = 0, int n = 12, V3 off = const V3(0, 0, 0), Color? stripe}) {
  final cc = c + off;
  final out = <Face>[];
  for (var i = 0; i < n; i++) {
    final a0 = 2 * pi * i / n + spin, a1 = 2 * pi * (i + 1) / n + spin;
    V3 q(double a, double z) => V3(cc.x + r * cos(a), cc.y + r * sin(a), cc.z + z);
    final color = (stripe != null && i == 0) ? stripe : col;
    out.add(Face([q(a0, -len / 2), q(a1, -len / 2), q(a1, len / 2), q(a0, len / 2)],
        color, id, cc));
  }
  return out;
}

class Scene {
  final List<Face> faces;
  final double beltSpeed;
  final bool downstreamStarved;
  const Scene(this.faces, this.beltSpeed, this.downstreamStarved);
}

const _frameCol = Color(0xFF8A9199);
const _darkCol = Color(0xFF3A4046);
const _motorCol = Color(0xFF2F6F9F);

Scene buildConveyor(SceneOpts o) {
  final f = <Face>[];
  final speed = switch (o.state) {
    MachineState.healthy => 1.0,
    MachineState.worn => 0.5,
    MachineState.broken => 0.0,
  };
  final ex = o.exploded ? 1.0 : 0.0;
  f.addAll(_box(const V3(0, 0.0, 0), const V3(7.2, 0.18, 1.6), _frameCol, null));
  for (final x in [-3.2, 0.0, 3.2]) {
    for (final z in [-0.7, 0.7]) {
      f.addAll(_box(V3(x, -0.6, z), const V3(0.16, 1.1, 0.16), _frameCol, null,
          off: V3(0, -0.5 * ex, 0)));
    }
  }
  const beltY = 0.55;
  f.addAll(_box(const V3(0, beltY, 0), const V3(6.8, 0.06, 1.3), _darkCol, 'p-belt',
      off: V3(0, 1.1 * ex, 0)));
  final phase = (o.t * speed * 1.2) % 1.0;
  for (var i = -4; i < 6; i++) {
    final x = -3.4 + (i + phase) * 0.9;
    if (x < -3.3 || x > 3.3) continue;
    f.addAll(_box(V3(x, beltY + 0.05, 0), const V3(0.1, 0.03, 1.2),
        const Color(0xFF6B737B), 'p-belt', off: V3(0, 1.1 * ex, 0)));
  }
  for (var i = 0; i < 7; i++) {
    final x = -3.0 + i;
    final bad = i == 3 && o.state != MachineState.healthy;
    final col = bad
        ? (o.state == MachineState.broken ? C.red : C.orange)
        : const Color(0xFFB7BDC3);
    final wobble = bad && o.state == MachineState.worn ? sin(o.t * 18) * 0.04 : 0.0;
    f.addAll(_cyl(V3(x, 0.28 + wobble, 0), 0.13, 1.3, col, 'p-roller',
        spin: o.t * speed * 6 + i, n: 10, stripe: Colors.white,
        off: V3(0, -0.7 * ex, 0)));
    for (final z in [-0.72, 0.72]) {
      f.addAll(_box(V3(x, 0.28, z), const V3(0.26, 0.26, 0.14),
          bad ? col : const Color(0xFF59616A), 'p-bearing',
          off: V3(0, -0.7 * ex, z * 0.8 * ex)));
    }
  }
  f.addAll(_box(const V3(-4.35, 0.25, 0), const V3(1.1, 0.75, 0.8), _motorCol, null,
      off: V3(-0.8 * ex, 0, 0)));
  f.addAll(_cyl(const V3(-3.55, 0.25, 0), 0.16, 0.5, C.orange, 'p-coupling',
      spin: o.t * speed * 4, n: 8, off: V3(-0.4 * ex, 0.9 * ex, 0), stripe: Colors.white));
  f.addAll(_box(const V3(-3.5, 0.25, 0), const V3(0.5, 0.55, 0.6), _darkCol, null,
      off: V3(-0.1 * ex, 0, 0)));
  f.addAll(_cyl(const V3(-3.5, 0.25, 0.34), 0.12, 0.05, const Color(0xFFD9B44A), 'p-seal',
      n: 10, off: V3(0, 0, 0.9 * ex)));
  f.addAll(_box(const V3(2.2, 0.55, 0.78), const V3(0.18, 0.18, 0.18), C.yellow, 'p-sensor',
      off: V3(0, 0.6 * ex, 0.9 * ex)));
  f.addAll(_box(const V3(4.5, 0.4, 0), const V3(1.3, 1.1, 1.5),
      o.state == MachineState.broken ? const Color(0xFFB0B4B8) : C.green, null,
      off: V3(0.8 * ex, 0, 0)));
  return Scene(f, speed, o.state == MachineState.broken);
}

class Camera {
  double yaw, pitch;
  Camera(this.yaw, this.pitch);
}

class Projected {
  final Path path;
  final Color color;
  final String? partId;
  final double depth;
  Projected(this.path, this.color, this.partId, this.depth);
}

/// Project faces, cull the hidden ones, shade, and sort far to near.
List<Projected> project(List<Face> faces, Camera cam, Size size, {double zoom = 1}) {
  final cy = cos(cam.yaw), sy = sin(cam.yaw);
  final cp = cos(cam.pitch), sp = sin(cam.pitch);
  V3 view(V3 p) {
    final x1 = p.x * cy + p.z * sy, z1 = -p.x * sy + p.z * cy;
    final y2 = p.y * cp - z1 * sp, z2 = p.y * sp + z1 * cp;
    return V3(x1, y2, z2);
  }

  const dist = 13.0;
  final scale = size.width / 9.5 * zoom;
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
    out.add(Projected(path, col, f.partId, fc.z));
  }
  out.sort((a, b) => a.depth.compareTo(b.depth));
  return out;
}
