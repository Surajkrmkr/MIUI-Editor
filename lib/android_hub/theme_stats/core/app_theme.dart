import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Neutral surfaces + one accent. Data colours: accent for the main series,
/// [up]/[down] only for change, [warn] only for "needs attention".
abstract final class AppColors {
  // Light
  static const bg = Color(0xFFF4F7F5);
  static const card = Color(0xFFFFFFFF);
  static const cardHi = Color(0xFFE7EFEA);
  static const pillBg = Color(0xFFE2EBE5);
  static const pillActive = Color(0xFFFFFFFF);
  static const line = Color(0xFFD8E2DC);
  static const text = Color(0xFF17251E);
  static const muted = Color(0xFF64736A);
  static const accent = Color(0xFF176B4A);

  // Dark
  static const darkBg = Color(0xFF101713);
  static const darkCard = Color(0xFF1A241E);
  static const darkCardHi = Color(0xFF26342B);
  static const darkPillBg = Color(0xFF26342B);
  static const darkPillActive = Color(0xFF35483B);
  static const darkLine = Color(0xFF35453A);
  static const darkText = Color(0xFFF0F5EF);
  static const darkMuted = Color(0xFFA5B5A9);
  static const darkAccent = Color(0xFFB6EB82);

  // Semantic (shared by both modes)
  static const up = Color(0xFF12B76A);
  static const down = Color(0xFFF04438);
  static const warn = Color(0xFFF79009);
  static const lime = Color(0xFFD5F79B);
  static const coral = Color(0xFFFFB6A3);
  static const sky = Color(0xFFB8DFF6);

  // Kept for older call sites.
  static const orange = warn;
  static const pink = Color(0xFFEE46BC);
  static const violet = accent;

  static bool _dark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;
  static Color bgOf(BuildContext c) => Theme.of(c).colorScheme.surface;
  static Color cardOf(BuildContext c) =>
      Theme.of(c).colorScheme.surfaceContainerLow;
  static Color cardHiOf(BuildContext c) =>
      Theme.of(c).colorScheme.surfaceContainerHighest;
  static Color pillBgOf(BuildContext c) =>
      Theme.of(c).colorScheme.secondaryContainer;
  static Color pillActiveOf(BuildContext c) =>
      Theme.of(c).colorScheme.primaryContainer;
  static Color lineOf(BuildContext c) => Theme.of(c).colorScheme.outlineVariant;
  static Color textOf(BuildContext c) => Theme.of(c).colorScheme.onSurface;
  static Color mutedOf(BuildContext c) =>
      Theme.of(c).colorScheme.onSurfaceVariant;
  static Color accentOf(BuildContext c) => Theme.of(c).colorScheme.primary;

  /// Price tiers $0.50 → $2.00 as one accent ramp, strongest first.
  static Color tierOf(BuildContext c, int index) => accentOf(
    c,
  ).withValues(alpha: const [1.0, .66, .42, .24][index.clamp(0, 3)]);

  /// Card elevation: a soft shadow in light mode, a hairline in dark mode.
  static List<BoxShadow> shadowOf(BuildContext c) => _dark(c)
      ? const []
      : [
          BoxShadow(
            color: const Color(0xFF0E1116).withValues(alpha: .04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: const Color(0xFF0E1116).withValues(alpha: .05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ];

  static const brand = LinearGradient(
    colors: [Color(0xFF176B4A), Color(0xFF31886A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const cool = brand;
}

/// One sans family everywhere; numbers use tabular figures so they don't
/// jitter while counting up. (`matrix`/`gothic` keep their old names.)
abstract final class AppFonts {
  static const tabular = [FontFeature.tabularFigures()];

  static TextStyle number({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double? letterSpacing,
    double? height,
  }) => TextStyle(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing ?? 0,
    height: height,
    fontFeatures: tabular,
  );

  static TextStyle matrix({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double? letterSpacing,
    double? height,
  }) => number(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
  );

  static TextStyle gothic({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
    double? height,
  }) => TextStyle(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
  );
}

/// Motion tokens: one curve family, three durations.
abstract final class Motion {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 700);
  static const curve = Curves.easeOutCubic;
  static const emphasized = Cubic(0.2, 0, 0, 1);
}

ThemeData buildTheme([
  Brightness brightness = Brightness.light,
  Color? seedColor,
]) {
  final isDark = brightness == Brightness.dark;
  final generated = ColorScheme.fromSeed(
    seedColor: seedColor ?? AppColors.accent,
    brightness: brightness,
  );
  final scheme = seedColor == null
      ? generated.copyWith(
          surface: isDark ? AppColors.darkBg : AppColors.bg,
          surfaceContainerLow: isDark ? AppColors.darkCard : AppColors.card,
          surfaceContainerHighest: isDark
              ? AppColors.darkCardHi
              : AppColors.cardHi,
          primary: isDark ? AppColors.darkAccent : AppColors.accent,
          onPrimary: isDark ? AppColors.text : Colors.white,
          secondary: isDark ? AppColors.coral : const Color(0xFF96513E),
          tertiary: isDark ? AppColors.sky : const Color(0xFF286580),
          onSurface: isDark ? AppColors.darkText : AppColors.text,
          onSurfaceVariant: isDark ? AppColors.darkMuted : AppColors.muted,
          outlineVariant: isDark ? AppColors.darkLine : AppColors.line,
        )
      : generated;
  final bg = scheme.surface;
  final card = scheme.surfaceContainerLow;
  final text = scheme.onSurface;
  final muted = scheme.onSurfaceVariant;
  final line = scheme.outlineVariant;
  final accent = scheme.primary;

  final base = ThemeData(
    fontFamily: 'Manrope',
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    splashFactory: InkSparkle.splashFactory,
  );
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: text,
        letterSpacing: 0,
      ),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
    ),
    cardTheme: CardThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      elevation: 0,
    ),
    dividerColor: line,
    dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(iconColor: muted, textColor: text),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? AppColors.darkCardHi : AppColors.text,
      contentTextStyle: TextStyle(
        color: isDark ? text : Colors.white,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
      linearTrackColor: line,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : line,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: scheme.onPrimary,
        minimumSize: const Size(0, 52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: text,
        minimumSize: const Size(0, 52),
        side: BorderSide(color: line),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: accent),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: line,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: line),
      ),
      elevation: 8,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? AppColors.darkCardHi : AppColors.card,
      isDense: true,
      hintStyle: TextStyle(color: muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: accent, width: 1.4),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      },
    ),
    textTheme: base.textTheme
        .apply(bodyColor: text, displayColor: text)
        .copyWith(
          headlineLarge: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 32,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: text,
          ),
          headlineMedium: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 28,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: text,
          ),
          headlineSmall: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 24,
            height: 1.3,
            fontWeight: FontWeight.w800,
            color: text,
          ),
          titleLarge: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 20,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: text,
          ),
          titleMedium: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 16,
            height: 1.4,
            fontWeight: FontWeight.w700,
            color: text,
          ),
        ),
  );
}

abstract final class Fmt {
  static final _n = NumberFormat.decimalPattern('en_IN');
  static final _compact = NumberFormat.compact(locale: 'en_IN');

  static String count(int v) => _n.format(v);
  static String compact(num v) =>
      v.abs() < 10000 ? _n.format(v.round()) : _compact.format(v);
  static String pct(double v) => '${v.abs().toStringAsFixed(1)}%';

  /// `+12.4%` / `−3.0%`, or an en dash when there is nothing to compare with.
  static String signedPct(double? v) {
    if (v == null || !v.isFinite) return '–';
    if (v.abs() < .05) return '0%';
    return '${v > 0 ? '+' : '−'}${v.abs() >= 100 ? v.abs().toStringAsFixed(0) : v.abs().toStringAsFixed(1)}%';
  }

  static String signed(num v) =>
      v == 0 ? '0' : '${v > 0 ? '+' : '−'}${compact(v.abs())}';
  static String money(double v) => '\$${NumberFormat('#,##0.00').format(v)}';
  static String moneyCompact(double v) =>
      v >= 10000 ? '\$${_compact.format(v)}' : money(v);
  static String decimal(double v) =>
      v >= 100 ? _n.format(v.round()) : v.toStringAsFixed(1);
  static String price(int cents) =>
      cents == 0 ? 'Free' : '\$${(cents / 100).toStringAsFixed(2)}';

  static String ago(int? millis) {
    if (millis == null) return 'never';
    final d = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(millis),
    );
    if (d.inMinutes < 1) return 'just now';
    if (d.inHours < 1) return '${d.inMinutes} min ago';
    if (d.inDays < 1) return '${d.inHours} h ago';
    return '${d.inDays} d ago';
  }
}

/// ISO 3166 region codes the data center reports most often.
String regionName(String code) {
  const names = {
    'IN': 'India',
    'ID': 'Indonesia',
    'RU': 'Russia',
    'BR': 'Brazil',
    'TR': 'Türkiye',
    'VN': 'Vietnam',
    'PH': 'Philippines',
    'MX': 'Mexico',
    'BD': 'Bangladesh',
    'PK': 'Pakistan',
    'NG': 'Nigeria',
    'EG': 'Egypt',
    'TH': 'Thailand',
    'MY': 'Malaysia',
    'CO': 'Colombia',
    'PE': 'Peru',
    'AR': 'Argentina',
    'CL': 'Chile',
    'UA': 'Ukraine',
    'PL': 'Poland',
    'DE': 'Germany',
    'FR': 'France',
    'ES': 'Spain',
    'IT': 'Italy',
    'GB': 'United Kingdom',
    'US': 'United States',
    'SA': 'Saudi Arabia',
    'AE': 'UAE',
    'IQ': 'Iraq',
    'MA': 'Morocco',
    'DZ': 'Algeria',
    'KE': 'Kenya',
    'NP': 'Nepal',
    'LK': 'Sri Lanka',
    'KZ': 'Kazakhstan',
    'UZ': 'Uzbekistan',
    'MM': 'Myanmar',
    'KH': 'Cambodia',
    'TW': 'Taiwan',
    'HK': 'Hong Kong',
    'KR': 'South Korea',
    'JP': 'Japan',
    'IR': 'Iran',
    'RO': 'Romania',
    'GR': 'Greece',
    'PT': 'Portugal',
    'NL': 'Netherlands',
    'BY': 'Belarus',
    'VE': 'Venezuela',
    'EC': 'Ecuador',
    'GT': 'Guatemala',
    'BO': 'Bolivia',
    'GH': 'Ghana',
    'TZ': 'Tanzania',
    'ET': 'Ethiopia',
  };
  final c = code.toUpperCase();
  if (c.isEmpty || c == 'OTHER' || c == 'OTHERS' || c == '-1')
    return 'Other regions';
  return names[c] ?? c;
}
