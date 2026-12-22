import 'package:material_ui/material_ui.dart';

@immutable
class KauriColors extends ThemeExtension<KauriColors> {
  const KauriColors({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentSoft,
    required this.accentText,
    required this.warn,
    required this.warnSoft,
    required this.danger,
    required this.dangerSoft,
    required this.barTrack,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentSoft;
  final Color accentText;
  final Color warn;
  final Color warnSoft;
  final Color danger;
  final Color dangerSoft;
  final Color barTrack;

  static const light = KauriColors(
    bg: Color(0xFFF6F7F4),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEEF1EC),
    border: Color(0xFFE2E6DF),
    text: Color(0xFF15211C),
    muted: Color(0xFF5F6E67),
    accent: Color(0xFF0F6B54),
    accentSoft: Color(0xFFE3F1EC),
    accentText: Color(0xFFFFFFFF),
    warn: Color(0xFFB86E14),
    warnSoft: Color(0xFFFCF2E3),
    danger: Color(0xFFB93B35),
    dangerSoft: Color(0xFFFBEAE9),
    barTrack: Color(0xFFD7DDD5),
  );

  static const dark = KauriColors(
    bg: Color(0xFF101614),
    surface: Color(0xFF18211E),
    surfaceAlt: Color(0xFF202C28),
    border: Color(0xFF2B3934),
    text: Color(0xFFEDF2EF),
    muted: Color(0xFF93A49C),
    accent: Color(0xFF32B38F),
    accentSoft: Color(0xFF17342B),
    accentText: Color(0xFF0C1A15),
    warn: Color(0xFFE09F43),
    warnSoft: Color(0xFF332717),
    danger: Color(0xFFE66F6A),
    dangerSoft: Color(0xFF361E1D),
    barTrack: Color(0xFF2B3934),
  );

  Color statusColor(double ratio) {
    if (ratio > 0.95) return danger;
    if (ratio >= 0.75) return warn;
    return accent;
  }

  Color statusSoftColor(double ratio) {
    if (ratio > 0.95) return dangerSoft;
    if (ratio >= 0.75) return warnSoft;
    return accentSoft;
  }

  String statusLabel(double ratio) {
    if (ratio > 1.0) return 'Dépassé';
    if (ratio > 0.95) return 'Critique';
    if (ratio >= 0.75) return 'Attention';
    return 'Maîtrisé';
  }

  @override
  KauriColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? text,
    Color? muted,
    Color? accent,
    Color? accentSoft,
    Color? accentText,
    Color? warn,
    Color? warnSoft,
    Color? danger,
    Color? dangerSoft,
    Color? barTrack,
  }) {
    return KauriColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentText: accentText ?? this.accentText,
      warn: warn ?? this.warn,
      warnSoft: warnSoft ?? this.warnSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      barTrack: barTrack ?? this.barTrack,
    );
  }

  @override
  KauriColors lerp(ThemeExtension<KauriColors>? other, double t) {
    if (other is! KauriColors) return this;
    return KauriColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnSoft: Color.lerp(warnSoft, other.warnSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      barTrack: Color.lerp(barTrack, other.barTrack, t)!,
    );
  }
}

extension KauriThemeContext on BuildContext {
  KauriColors get kauri => Theme.of(this).extension<KauriColors>()!;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}

ThemeData buildKauriTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? KauriColors.dark : KauriColors.light;

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: palette.accent,
    onPrimary: palette.accentText,
    secondary: palette.accentSoft,
    onSecondary: palette.accent,
    error: palette.danger,
    onError: Colors.white,
    surface: palette.surface,
    onSurface: palette.text,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: palette.bg,
    dividerColor: palette.border,
    cardColor: palette.surface,
    extensions: [palette],
    appBarTheme: AppBarTheme(
      backgroundColor: palette.bg,
      foregroundColor: palette.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: palette.text,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? const Color(0xFFEDF2EF) : const Color(0xFF15211C),
      contentTextStyle: TextStyle(
        color: isDark ? const Color(0xFF101614) : Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      hintStyle: TextStyle(color: palette.muted, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: palette.accent, width: 1.5),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: palette.accent,
      inactiveTrackColor: palette.barTrack,
      thumbColor: palette.accent,
      overlayColor: palette.accent.withValues(alpha: 0.14),
      trackHeight: 5,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? palette.accent
            : palette.barTrack;
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
  );
}
