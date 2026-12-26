import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ArenaPalette extends ThemeExtension<ArenaPalette> {
  const ArenaPalette({
    required this.isDark,
    required this.bgBase,
    required this.bgElevated,
    required this.gridDot,
    required this.orbX,
    required this.orbO,
    required this.orbAccent,
    required this.surfaceCard,
    required this.surfaceCardStrong,
    required this.surfaceSubtle,
    required this.surfaceHover,
    required this.surfaceCell,
    required this.surfaceCellHover,
    required this.surfaceModal,
    required this.borderSubtle,
    required this.borderStrong,
    required this.borderHighlight,
    required this.borderCell,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textFaint,
    required this.xColor,
    required this.xStrong,
    required this.xSoft,
    required this.xBorder,
    required this.xGlow,
    required this.oColor,
    required this.oStrong,
    required this.oSoft,
    required this.oBorder,
    required this.oGlow,
    required this.accentIndigo,
    required this.accentViolet,
    required this.drawColor,
    required this.drawSoft,
    required this.drawBorder,
    required this.dangerColor,
    required this.dangerSoft,
    required this.dangerBorder,
    required this.successColor,
    required this.successSoft,
  });

  final bool isDark;
  final Color bgBase;
  final Color bgElevated;
  final Color gridDot;
  final Color orbX;
  final Color orbO;
  final Color orbAccent;
  final Color surfaceCard;
  final Color surfaceCardStrong;
  final Color surfaceSubtle;
  final Color surfaceHover;
  final Color surfaceCell;
  final Color surfaceCellHover;
  final Color surfaceModal;
  final Color borderSubtle;
  final Color borderStrong;
  final Color borderHighlight;
  final Color borderCell;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textFaint;
  final Color xColor;
  final Color xStrong;
  final Color xSoft;
  final Color xBorder;
  final Color xGlow;
  final Color oColor;
  final Color oStrong;
  final Color oSoft;
  final Color oBorder;
  final Color oGlow;
  final Color accentIndigo;
  final Color accentViolet;
  final Color drawColor;
  final Color drawSoft;
  final Color drawBorder;
  final Color dangerColor;
  final Color dangerSoft;
  final Color dangerBorder;
  final Color successColor;
  final Color successSoft;

  static const ArenaPalette light = ArenaPalette(
    isDark: false,
    bgBase: Color(0xFFF4F7FC),
    bgElevated: Color(0xFFFFFFFF),
    gridDot: Color(0x1F4F6280),
    orbX: Color(0x3D38BDF8),
    orbO: Color(0x2EFB7185),
    orbAccent: Color(0x2EA78BFA),
    surfaceCard: Color(0xCCFFFFFF),
    surfaceCardStrong: Color(0xF0FFFFFF),
    surfaceSubtle: Color(0xEBF1F5FC),
    surfaceHover: Color(0xF0E2EAF7),
    surfaceCell: Color(0xF5FFFFFF),
    surfaceCellHover: Color(0xFFECF8FF),
    surfaceModal: Color(0xF7FFFFFF),
    borderSubtle: Color(0x171E3A5F),
    borderStrong: Color(0x291E3A5F),
    borderHighlight: Color(0xF2FFFFFF),
    borderCell: Color(0x1A1E3A5F),
    textPrimary: Color(0xFF142033),
    textSecondary: Color(0xFF33455E),
    textMuted: Color(0xFF5D708A),
    textFaint: Color(0xFF899BB3),
    xColor: Color(0xFF0284C7),
    xStrong: Color(0xFF0EA5E9),
    xSoft: Color(0x1C0EA5E9),
    xBorder: Color(0x5C0EA5E9),
    xGlow: Color(0x3D0EA5E9),
    oColor: Color(0xFFE11D48),
    oStrong: Color(0xFFF43F5E),
    oSoft: Color(0x1AF43F5E),
    oBorder: Color(0x57F43F5E),
    oGlow: Color(0x38F43F5E),
    accentIndigo: Color(0xFF6366F1),
    accentViolet: Color(0xFF8B5CF6),
    drawColor: Color(0xFFD97706),
    drawSoft: Color(0x21F59E0B),
    drawBorder: Color(0x61F59E0B),
    dangerColor: Color(0xFFDC2626),
    dangerSoft: Color(0x1AEF4444),
    dangerBorder: Color(0x4DEF4444),
    successColor: Color(0xFF059669),
    successSoft: Color(0x1F10B981),
  );

  static const ArenaPalette dark = ArenaPalette(
    isDark: true,
    bgBase: Color(0xFF060913),
    bgElevated: Color(0xFF0B1120),
    gridDot: Color(0x1F94A3B8),
    orbX: Color(0x3822D3EE),
    orbO: Color(0x33F43F5E),
    orbAccent: Color(0x2E6366F1),
    surfaceCard: Color(0x9E0F172A),
    surfaceCardStrong: Color(0xD10D1324),
    surfaceSubtle: Color(0x801E293B),
    surfaceHover: Color(0x8C334155),
    surfaceCell: Color(0xB80F172A),
    surfaceCellHover: Color(0xE01E293B),
    surfaceModal: Color(0xF00A101F),
    borderSubtle: Color(0x2494A3B8),
    borderStrong: Color(0x4294A3B8),
    borderHighlight: Color(0x14FFFFFF),
    borderCell: Color(0x2994A3B8),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    textFaint: Color(0xFF64748B),
    xColor: Color(0xFF22D3EE),
    xStrong: Color(0xFF38BDF8),
    xSoft: Color(0x2422D3EE),
    xBorder: Color(0x6B22D3EE),
    xGlow: Color(0x7A22D3EE),
    oColor: Color(0xFFFB7185),
    oStrong: Color(0xFFF43F5E),
    oSoft: Color(0x24FB7185),
    oBorder: Color(0x6BFB7185),
    oGlow: Color(0x7AF43F5E),
    accentIndigo: Color(0xFF818CF8),
    accentViolet: Color(0xFFA78BFA),
    drawColor: Color(0xFFFBBF24),
    drawSoft: Color(0x24FBBF24),
    drawBorder: Color(0x5CFBBF24),
    dangerColor: Color(0xFFF87171),
    dangerSoft: Color(0x24F87171),
    dangerBorder: Color(0x5CF87171),
    successColor: Color(0xFF34D399),
    successSoft: Color(0x2434D399),
  );

  @override
  ArenaPalette copyWith({bool? isDark}) => this;

  @override
  ArenaPalette lerp(ThemeExtension<ArenaPalette>? other, double t) {
    if (other is! ArenaPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension ArenaPaletteContext on BuildContext {
  ArenaPalette get palette =>
      Theme.of(this).extension<ArenaPalette>() ?? ArenaPalette.light;

  TextStyle displayText({
    double size = 16,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    final p = palette;
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color ?? p.textPrimary,
      letterSpacing: letterSpacing,
      height: height,
    ).copyWith(
      fontFamilyFallback: const ['Noto Sans Bengali', 'Inter', 'sans-serif'],
    );
  }

  TextStyle bodyText({
    double size = 13.5,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    final p = palette;
    return GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color ?? p.textPrimary,
      letterSpacing: letterSpacing,
      height: height,
    ).copyWith(
      fontFamilyFallback: const ['Noto Sans Bengali', 'sans-serif'],
    );
  }
}

ThemeData buildArenaTheme(bool isDark) {
  final p = isDark ? ArenaPalette.dark : ArenaPalette.light;
  final base = isDark ? ThemeData.dark(useMaterial3: true) : ThemeData.light(useMaterial3: true);
  final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
    bodyColor: p.textPrimary,
    displayColor: p.textPrimary,
  );
  return base.copyWith(
    scaffoldBackgroundColor: p.bgBase,
    colorScheme: ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: p.xColor,
      onPrimary: Colors.white,
      secondary: p.oColor,
      onSecondary: Colors.white,
      error: p.dangerColor,
      onError: Colors.white,
      surface: p.bgElevated,
      onSurface: p.textPrimary,
    ),
    textTheme: textTheme,
    extensions: [p],
  );
}
