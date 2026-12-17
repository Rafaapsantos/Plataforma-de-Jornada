import 'package:flutter/material.dart';

class DsColors extends ThemeExtension<DsColors> {
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color onPrimarySoft;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color working;
  final Color workingSoft;
  final Color breakTime;
  final Color breakSoft;
  final Color off;
  final Color offSoft;
  final Color danger;
  final Color dangerSoft;
  final Color info;
  final Color infoSoft;
  final Color heroStart;
  final Color heroEnd;
  static const light = DsColors(
    primary: Color(0xFF4338CA),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFEEF0FF),
    onPrimarySoft: Color(0xFF3730A3),
    background: Color(0xFFF6F7FB),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF0F2F8),
    border: Color(0xFFE2E5EF),
    text: Color(0xFF14162B),
    textMuted: Color(0xFF5B6078),
    working: Color(0xFF146C37),
    workingSoft: Color(0xFFE3F6EA),
    breakTime: Color(0xFF97470A),
    breakSoft: Color(0xFFFDF0DC),
    off: Color(0xFF4B5568),
    offSoft: Color(0xFFECEEF3),
    danger: Color(0xFFB3261E),
    dangerSoft: Color(0xFFFDEBEA),
    info: Color(0xFF075F8F),
    infoSoft: Color(0xFFE2F2FB),
    heroStart: Color(0xFF4338CA),
    heroEnd: Color(0xFF6D28D9),
  );
  static const dark = DsColors(
    primary: Color(0xFFA5ADFF),
    onPrimary: Color(0xFF14163A),
    primarySoft: Color(0xFF262A55),
    onPrimarySoft: Color(0xFFD5D8FF),
    background: Color(0xFF0E1020),
    surface: Color(0xFF171A2E),
    surfaceAlt: Color(0xFF20233B),
    border: Color(0xFF2D314D),
    text: Color(0xFFEEF0FA),
    textMuted: Color(0xFFA7ACC6),
    working: Color(0xFF6FDC97),
    workingSoft: Color(0xFF143524),
    breakTime: Color(0xFFF5B765),
    breakSoft: Color(0xFF3B2A12),
    off: Color(0xFFB9C0D4),
    offSoft: Color(0xFF262A40),
    danger: Color(0xFFFF9A93),
    dangerSoft: Color(0xFF3F1D20),
    info: Color(0xFF7FCDF5),
    infoSoft: Color(0xFF11324A),
    heroStart: Color(0xFF3A3F9E),
    heroEnd: Color(0xFF5B2BA8),
  );

  const DsColors({
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.working,
    required this.workingSoft,
    required this.breakTime,
    required this.breakSoft,
    required this.off,
    required this.offSoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.heroStart,
    required this.heroEnd,
  });

  static DsColors of(BuildContext context) {
    return Theme.of(context).extension<DsColors>()!;
  }

  @override
  DsColors copyWith() => this;

  @override
  DsColors lerp(DsColors? other, double t) {
    if (other == null) return this;
    return DsColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      onPrimarySoft: Color.lerp(onPrimarySoft, other.onPrimarySoft, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      working: Color.lerp(working, other.working, t)!,
      workingSoft: Color.lerp(workingSoft, other.workingSoft, t)!,
      breakTime: Color.lerp(breakTime, other.breakTime, t)!,
      breakSoft: Color.lerp(breakSoft, other.breakSoft, t)!,
      off: Color.lerp(off, other.off, t)!,
      offSoft: Color.lerp(offSoft, other.offSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}
