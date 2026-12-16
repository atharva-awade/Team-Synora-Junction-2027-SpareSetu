import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Floor-marking palette. Yellow is for actions only.
class C {
  static const concrete = Color(0xFFECEDEA);
  static const surface = Color(0xFFFFFFFF);
  static const graphite = Color(0xFF1E2226);
  static const steel = Color(0xFF5E656C);
  static const line = Color(0xFFD5D8D3);
  static const yellow = Color(0xFFFFC61A);
  static const green = Color(0xFF2E8B57);
  static const red = Color(0xFFD33A2C);
  static const orange = Color(0xFFE46F12);
  // Control room (stage background)
  static const night = Color(0xFF111518);
  static const night2 = Color(0xFF1A2025);
  static const nightLine = Color(0xFF2B343B);
  static const mist = Color(0xFF9AA4AC);
}

const double rSmall = 6;
const double rBig = 14;

/// Motion: three durations, one curve.
const dFast = Duration(milliseconds: 120);
const dMid = Duration(milliseconds: 200);
const dSlow = Duration(milliseconds: 320);
const kCurve = Curves.easeOutCubic;

TextStyle _t(double size, FontWeight w, {Color? color, double? height}) =>
    GoogleFonts.anekLatin(
      fontSize: size,
      fontWeight: w,
      color: color ?? C.graphite,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

class T {
  static TextStyle h1 = _t(26, FontWeight.w800, height: 1.1);
  static TextStyle h2 = _t(19, FontWeight.w700, height: 1.15);
  static TextStyle body = _t(15, FontWeight.w500, height: 1.3);
  static TextStyle small = _t(13, FontWeight.w500, color: C.steel, height: 1.25);
  static TextStyle label = _t(12, FontWeight.w700, color: C.steel);
  static TextStyle big = _t(40, FontWeight.w800, height: 1.0);
  static TextStyle mono(double size, {Color? color, FontWeight w = FontWeight.w700}) =>
      GoogleFonts.jetBrainsMono(fontSize: size, fontWeight: w, color: color ?? C.graphite);
  static TextStyle btn = _t(17, FontWeight.w800);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: C.concrete,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.yellow,
      primary: C.graphite,
      secondary: C.yellow,
      surface: C.surface,
    ),
    dividerColor: C.line,
    splashFactory: NoSplash.splashFactory,
  );
}
