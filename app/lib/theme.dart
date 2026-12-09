import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Minimal tünd palitra: bir əsas aksent (yaşıl) + Quran üçün qızılı.
class C {
  static const bg = Color(0xFF0B0D10);
  static const surface = Color(0xFF15181D);
  static const surface2 = Color(0xFF1D2128);
  static const surfaceHi = Color(0xFF1A1E24); // kartın yuxarı (işıqlı) kənarı
  static const border = Color(0xFF272C34);
  static const text = Color(0xFFF1F2F4);
  static const muted = Color(0xFF8E949D);
  static const faint = Color(0xFF5A5F68);
  static const accent = Color(0xFF6FCF97);
  static const onAccent = Color(0xFF0B1A12);
  static const gold = Color(0xFFD6B46A);
  static const danger = Color(0xFFE5737A);
}

/// Ölçü sistemi: radiuslar və kölgələr bir yerdə — kartlar eyni ailədən görünsün.
class R {
  static const card = 20.0;
  static const tile = 18.0;
  static const chip = 14.0;
}

/// Tünd fonda yumşaq, dərin kölgə (kartları fondan ayırır).
List<BoxShadow> softShadow([double strength = 1]) => [
  BoxShadow(
    color: Colors.black.withValues(alpha: 0.35 * strength),
    blurRadius: 18,
    offset: const Offset(0, 8),
  ),
];

ThemeData buildTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  final textTheme = GoogleFonts.interTextTheme(base.textTheme)
      .apply(bodyColor: C.text, displayColor: C.text);
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    colorScheme: const ColorScheme.dark(
      primary: C.accent,
      onPrimary: C.onAccent,
      secondary: C.gold,
      surface: C.surface,
      onSurface: C.text,
      error: C.danger,
    ),
    textTheme: textTheme,
    dividerColor: C.border,
    splashColor: Colors.white.withValues(alpha: 0.04),
    highlightColor: Colors.white.withValues(alpha: 0.03),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.bg,
      surfaceTintColor: Colors.transparent,
      indicatorColor: C.accent.withValues(alpha: 0.14),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => GoogleFonts.inter(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? C.text : C.muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? C.accent : C.muted,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: C.surface2,
      contentTextStyle: GoogleFonts.inter(color: C.text, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: C.faint,
    ),
  );
}

/// Dərs mətni üçün ərəb şrifti (Noto Naskh Arabic). height ≥ 1.8 — hərəkələr kəsilməsin.
TextStyle ar(
  double size, {
  Color color = C.text,
  FontWeight weight = FontWeight.w400,
}) => GoogleFonts.notoNaskhArabic(
  fontSize: size,
  height: 1.9,
  color: color,
  fontWeight: weight,
);

/// Quran mətni üçün ayrıca şrift (Amiri Quran).
TextStyle quranStyle(double size, {Color color = C.text}) =>
    GoogleFonts.amiriQuran(fontSize: size, height: 2.3, color: color);

TextStyle ui(
  double size, {
  Color color = C.text,
  FontWeight weight = FontWeight.w400,
  double? height,
}) => GoogleFonts.inter(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: height,
  // Böyük başlıqlarda hərflər bir az sıx — daha "çap olunmuş" görünür.
  letterSpacing: size >= 20 ? -0.3 : null,
);

/// Azərbaycan dilinə uyğun böyük hərf: i → İ, ı → I (Dart-ın
/// `toUpperCase()`-i dildən asılı deyil və "i"-ni "I" edir: "SƏHVLƏRI").
String azUpper(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
