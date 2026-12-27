import 'package:material_ui/material_ui.dart';

class AppColors {
  final Color bgPage;
  final Color bgCard;
  final Color bgSubtle;
  final Color border;
  final Color borderStrong;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color brand;
  final Color brandHover;
  final Color brandSoft;
  final Color brandBorder;
  final Color brandInk;
  final Color tealSoft;
  final Color tealBorder;
  final Color tealInk;
  final Color amberSoft;
  final Color amberBorder;
  final Color amberInk;
  final Color danger;
  final Color dangerSoft;
  final Color dangerBorder;
  final Color dangerInk;
  final Color heroStart;
  final Color heroEnd;

  const AppColors({
    required this.bgPage,
    required this.bgCard,
    required this.bgSubtle,
    required this.border,
    required this.borderStrong,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.brand,
    required this.brandHover,
    required this.brandSoft,
    required this.brandBorder,
    required this.brandInk,
    required this.tealSoft,
    required this.tealBorder,
    required this.tealInk,
    required this.amberSoft,
    required this.amberBorder,
    required this.amberInk,
    required this.danger,
    required this.dangerSoft,
    required this.dangerBorder,
    required this.dangerInk,
    required this.heroStart,
    required this.heroEnd,
  });

  static const light = AppColors(
    bgPage: Color(0xFFF2F6F4),
    bgCard: Color(0xFFFFFFFF),
    bgSubtle: Color(0xFFEBF2EE),
    border: Color(0xFFD6E2DC),
    borderStrong: Color(0xFFB8CBC1),
    inkPrimary: Color(0xFF0F1F1A),
    inkSecondary: Color(0xFF415950),
    inkMuted: Color(0xFF4C635A),
    brand: Color(0xFF0B6E4F),
    brandHover: Color(0xFF08573E),
    brandSoft: Color(0xFFECFDF5),
    brandBorder: Color(0xFFA7F3D0),
    brandInk: Color(0xFF065F46),
    tealSoft: Color(0xFFECFEFF),
    tealBorder: Color(0xFFA5F3FC),
    tealInk: Color(0xFF155E75),
    amberSoft: Color(0xFFFEF3C7),
    amberBorder: Color(0xFFFCD34D),
    amberInk: Color(0xFF92400E),
    danger: Color(0xFFBE123C),
    dangerSoft: Color(0xFFFEF2F2),
    dangerBorder: Color(0xFFFECDD3),
    dangerInk: Color(0xFF9F1239),
    heroStart: Color(0xFF0A5C44),
    heroEnd: Color(0xFF0E7458),
  );

  static const dark = AppColors(
    bgPage: Color(0xFF07100E),
    bgCard: Color(0xFF11211E),
    bgSubtle: Color(0xFF172B27),
    border: Color(0xFF233B36),
    borderStrong: Color(0xFF32524B),
    inkPrimary: Color(0xFFF1F7F4),
    inkSecondary: Color(0xFFA9BFB6),
    inkMuted: Color(0xFF93ABA1),
    brand: Color(0xFF10B981),
    brandHover: Color(0xFF34D399),
    brandSoft: Color(0xFF0D2D24),
    brandBorder: Color(0xFF1A5C48),
    brandInk: Color(0xFF6EE7B7),
    tealSoft: Color(0xFF0D2631),
    tealBorder: Color(0xFF1C4E63),
    tealInk: Color(0xFF7DD3FC),
    amberSoft: Color(0xFF2B200B),
    amberBorder: Color(0xFF6B4C12),
    amberInk: Color(0xFFFCD34D),
    danger: Color(0xFFF43F5E),
    dangerSoft: Color(0xFF2E1118),
    dangerBorder: Color(0xFF6E1D30),
    dangerInk: Color(0xFFFDA4AF),
    heroStart: Color(0xFF094A37),
    heroEnd: Color(0xFF0F634B),
  );

  static AppColors of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class AppTheme {
  static ThemeData build(Brightness brightness) {
    final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: c.bgPage,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: const Color(0xFF0B6E4F),
        onPrimary: Colors.white,
        secondary: c.brand,
        onSecondary: isDark ? const Color(0xFF07100E) : Colors.white,
        error: c.danger,
        onError: Colors.white,
        surface: c.bgCard,
        onSurface: c.inkPrimary,
      ),
      dividerColor: c.border,
      cardTheme: CardThemeData(
        color: c.bgCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.bgCard,
        foregroundColor: c.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: c.inkPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.bgCard,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        hintStyle: TextStyle(color: c.inkMuted, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.brand, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF0B6E4F),
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.bgSubtle,
          foregroundColor: c.inkPrimary,
          minimumSize: const Size(0, 44),
          side: BorderSide(color: c.borderStrong),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF172B27) : const Color(0xFF0F1F1A),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

const TextStyle kTabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
