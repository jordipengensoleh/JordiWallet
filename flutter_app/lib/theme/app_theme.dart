import 'package:material_ui/material_ui.dart';

enum AppThemeKind {
  light('light', 'Terang', 'Botanical Emerald'),
  dark('dark', 'Gelap', 'Deep Pine'),
  softGradient('soft_gradient', 'Gradien Lembut', 'Nyaman di mata'),
  modernGlass('modern_glass', 'Modern Glass', 'Liquid Glass + Neon');

  final String id;
  final String label;
  final String subtitle;

  const AppThemeKind(this.id, this.label, this.subtitle);

  static AppThemeKind fromId(String? id) {
    for (final k in values) {
      if (k.id == id) return k;
    }
    return AppThemeKind.light;
  }

  bool get isDark => this == dark || this == modernGlass;
}

class AppColors extends ThemeExtension<AppColors> {
  final AppThemeKind kind;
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
    required this.kind,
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

  bool get isGlass => kind == AppThemeKind.modernGlass;
  bool get isSoftGradient => kind == AppThemeKind.softGradient;

  Color get inkInactive => isGlass ? const Color(0xFF6B7384) : inkSecondary;

  List<Shadow> get activeNeonShadows => isGlass
      ? const [
          Shadow(color: Color(0x99FFFFFF), blurRadius: 5),
          Shadow(color: Color(0x5CE8F3FF), blurRadius: 14),
          Shadow(color: Color(0x30FFFFFF), blurRadius: 26),
        ]
      : const [];

  List<Shadow> get softNeonShadows => isGlass
      ? const [
          Shadow(color: Color(0x78FFFFFF), blurRadius: 6),
          Shadow(color: Color(0x40E8F3FF), blurRadius: 16),
          Shadow(color: Color(0x1EFFFFFF), blurRadius: 28),
        ]
      : const [];

  static const light = AppColors(
    kind: AppThemeKind.light,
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
    kind: AppThemeKind.dark,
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

  // Soft eye-comfort sage-mist to lavender-warm gradient theme
  static const softGradient = AppColors(
    kind: AppThemeKind.softGradient,
    bgPage: Color(0xFFEBF2F0),
    bgCard: Color(0xDEFFFFFF),
    bgSubtle: Color(0xB8E3ECE9),
    border: Color(0xFFC8DBD5),
    borderStrong: Color(0xFFAEC8C0),
    inkPrimary: Color(0xFF152622),
    inkSecondary: Color(0xFF47605A),
    inkMuted: Color(0xFF5A736C),
    brand: Color(0xFF1A7F64),
    brandHover: Color(0xFF136851),
    brandSoft: Color(0xFFE4F6EF),
    brandBorder: Color(0xFF9FE0CB),
    brandInk: Color(0xFF0F5E48),
    tealSoft: Color(0xFFE6F4F8),
    tealBorder: Color(0xFFA5D8E6),
    tealInk: Color(0xFF1A5B6E),
    amberSoft: Color(0xFFFBF2DC),
    amberBorder: Color(0xFFEED08B),
    amberInk: Color(0xFF8C5311),
    danger: Color(0xFFC23B55),
    dangerSoft: Color(0xFFFCECEF),
    dangerBorder: Color(0xFFF3BFC9),
    dangerInk: Color(0xFF9B243C),
    heroStart: Color(0xFF1B6B5C),
    heroEnd: Color(0xFF3A838A),
  );

  // Modern Liquid Glass (pure black base, dark grey inactive, crystal transparent center + border-only neon white glow)
  static const modernGlass = AppColors(
    kind: AppThemeKind.modernGlass,
    bgPage: Color(0xFF030407),
    bgCard: Color(0xD906080D),
    bgSubtle: Color(0x73080B12),
    border: Color(0x26FFFFFF),
    borderStrong: Color(0x3DFFFFFF),
    inkPrimary: Color(0xFFF5F8FF),
    inkSecondary: Color(0xFF7D8699),
    inkMuted: Color(0xFF5D6577),
    brand: Color(0xFFFFFFFF),
    brandHover: Color(0xFFE5ECF6),
    brandSoft: Color(0x14FFFFFF),
    brandBorder: Color(0x75FFFFFF),
    brandInk: Color(0xFFFFFFFF),
    tealSoft: Color(0x1A38BDF8),
    tealBorder: Color(0x597DD3FC),
    tealInk: Color(0xFFBAE6FD),
    amberSoft: Color(0x1AF59E0B),
    amberBorder: Color(0x59FCD34D),
    amberInk: Color(0xFFFDE68A),
    danger: Color(0xFFF43F5E),
    dangerSoft: Color(0x21F43F5E),
    dangerBorder: Color(0x66FDA4AF),
    dangerInk: Color(0xFFFECDD3),
    heroStart: Color(0xA6080B12),
    heroEnd: Color(0x850D121D),
  );

  static AppColors forKind(AppThemeKind kind) {
    switch (kind) {
      case AppThemeKind.light:
        return light;
      case AppThemeKind.dark:
        return dark;
      case AppThemeKind.softGradient:
        return softGradient;
      case AppThemeKind.modernGlass:
        return modernGlass;
    }
  }

  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  AppColors copyWith({AppThemeKind? kind}) => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return t < 0.5 ? this : other;
  }
}

class AppTheme {
  static final Map<AppThemeKind, ThemeData> _cache = {};

  static ThemeData buildForId(String themeId) {
    final kind = AppThemeKind.fromId(themeId);
    return _cache.putIfAbsent(kind, () => _createTheme(kind));
  }

  static ThemeData _createTheme(AppThemeKind kind) {
    final c = AppColors.forKind(kind);
    final isDark = kind.isDark;
    final isGlass = kind == AppThemeKind.modernGlass;

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: (isGlass || kind == AppThemeKind.softGradient) ? Colors.transparent : c.bgPage,
      extensions: [c],
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: isGlass ? const Color(0xFFEFF4FC) : c.brand,
        onPrimary: isGlass ? const Color(0xFF0A0D14) : Colors.white,
        secondary: c.brand,
        onSecondary: isDark ? const Color(0xFF07100E) : Colors.white,
        error: c.danger,
        onError: Colors.white,
        surface: isGlass ? const Color(0xFF10141D) : c.bgCard,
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
        backgroundColor: isGlass
            ? const Color(0x990D1017)
            : (kind == AppThemeKind.softGradient ? const Color(0xCCFFFFFF) : c.bgCard),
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
        fillColor: isGlass ? const Color(0x73141822) : c.bgCard,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        hintStyle: TextStyle(color: c.inkMuted, fontSize: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isGlass ? 16 : 12),
          borderSide: BorderSide(color: c.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isGlass ? 16 : 12),
          borderSide: BorderSide(color: c.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(isGlass ? 16 : 12),
          borderSide: BorderSide(color: isGlass ? Colors.white : c.brand, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isGlass ? const Color(0x3805070C) : (kind == AppThemeKind.softGradient ? const Color(0xFF1A7F64) : const Color(0xFF0B6E4F)),
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          side: isGlass ? const BorderSide(color: Color(0xB8FFFFFF), width: 1.15) : BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isGlass ? 14 : 12)),
          textStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            shadows: isGlass ? c.activeNeonShadows : null,
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: isGlass ? Colors.transparent : c.bgSubtle,
          foregroundColor: isGlass ? Colors.white : c.inkPrimary,
          minimumSize: const Size(0, 44),
          side: BorderSide(color: isGlass ? const Color(0x73FFFFFF) : c.borderStrong),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(isGlass ? 14 : 12)),
          textStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            shadows: isGlass ? c.softNeonShadows : null,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isGlass
            ? const Color(0xE6151924)
            : (isDark ? const Color(0xFF172B27) : const Color(0xFF0F1F1A)),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isGlass ? const BorderSide(color: Color(0x47FFFFFF)) : BorderSide.none,
        ),
      ),
    );
  }
}

const TextStyle kTabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
