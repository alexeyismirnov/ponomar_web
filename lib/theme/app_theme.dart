import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bundled font families.
const String displayFont = 'CormorantGaramond';
const String bodyFont = 'Inter';

const List<String> _fallback = ['Inter', 'Noto Sans CJK SC', 'Noto Sans CJK TC', 'sans-serif'];

/// Persisted theme mode for the standalone web app.
/// Inside Telegram the app follows the Telegram color scheme instead.
class ThemeController {
  static const _key = 'theme_mode';
  static final ValueNotifier<ThemeMode> notifier = ValueNotifier(ThemeMode.system);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    notifier.value = _parse(prefs.getString(_key));
  }

  static ThemeMode _parse(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static Future<void> set(ThemeMode mode) async {
    notifier.value = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }

  static Future<void> toggle() async {
    // Prefer the effective brightness so the first click from ThemeMode.system
    // flips to the opposite concrete mode and persists it.
    final isDark = notifier.value == ThemeMode.dark ||
        (notifier.value == ThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
    await set(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}

/// Brand palette. Parchment + oxblood + antique gold.
@immutable
class PonomarPalette extends ThemeExtension<PonomarPalette> {
  final Color parchment; // app background
  final Color surface; // cards
  final Color surfaceAlt; // sunken / chips / hover
  final Color border; // hairline borders
  final Color ink; // primary text
  final Color muted; // secondary text
  final Color accent; // oxblood — primary actions, brand
  final Color onAccent;
  final Color gold; // secondary accent
  final Color feast; // feast-day red
  final Color shadow;

  const PonomarPalette({
    required this.parchment,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.gold,
    required this.feast,
    required this.shadow,
  });

  static const light = PonomarPalette(
    parchment: Color(0xFFF5F0E6),
    surface: Color(0xFFFFFDF6),
    surfaceAlt: Color(0xFFECE6D7),
    border: Color(0xFFE0D8C8),
    ink: Color(0xFF2B251D),
    muted: Color(0xFF6F6455),
    accent: Color(0xFF8C3A2B),
    onAccent: Color(0xFFFBF3E7),
    gold: Color(0xFFA87B2A),
    feast: Color(0xFFB23A2E),
    shadow: Color(0x142B251D),
  );

  static const dark = PonomarPalette(
    parchment: Color(0xFF16120E),
    surface: Color(0xFF201B16),
    surfaceAlt: Color(0xFF2A251F),
    border: Color(0xFF38312A),
    ink: Color(0xFFEAE2D2),
    muted: Color(0xFFA89B85),
    accent: Color(0xFFCF8763),
    onAccent: Color(0xFF241611),
    gold: Color(0xFFD3A955),
    feast: Color(0xFFE07A5F),
    shadow: Color(0x66000000),
  );

  @override
  PonomarPalette copyWith({
    Color? parchment,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? ink,
    Color? muted,
    Color? accent,
    Color? onAccent,
    Color? gold,
    Color? feast,
    Color? shadow,
  }) {
    return PonomarPalette(
      parchment: parchment ?? this.parchment,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      gold: gold ?? this.gold,
      feast: feast ?? this.feast,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  PonomarPalette lerp(ThemeExtension<PonomarPalette>? other, double t) {
    if (other is! PonomarPalette) return this;
    return PonomarPalette(
      parchment: Color.lerp(parchment, other.parchment, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      feast: Color.lerp(feast, other.feast, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension PonomarPaletteX on BuildContext {
  PonomarPalette get palette => Theme.of(this).extension<PonomarPalette>()!;
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light, PonomarPalette.light);
  static ThemeData dark() => _build(Brightness.dark, PonomarPalette.dark);

  static TextTheme _textTheme(PonomarPalette p) {
    TextStyle display(double size, FontWeight weight,
            {double height = 1.12, double spacing = 0}) =>
        TextStyle(
          fontFamily: displayFont,
          fontFamilyFallback: const ['Georgia', ..._fallback],
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: spacing,
          color: p.ink,
        );

    TextStyle body(double size, FontWeight weight,
            {double height = 1.45, double spacing = 0, Color? color}) =>
        TextStyle(
          fontFamily: bodyFont,
          fontFamilyFallback: _fallback,
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: spacing,
          color: color ?? p.ink,
        );

    return TextTheme(
      displayLarge: display(44, FontWeight.w600, height: 1.05),
      displayMedium: display(34, FontWeight.w600, height: 1.1),
      headlineMedium: display(27, FontWeight.w600, height: 1.15),
      headlineSmall: display(21, FontWeight.w600, height: 1.2),
      titleLarge: display(21, FontWeight.w600, height: 1.2),
      titleMedium: body(15.5, FontWeight.w600, height: 1.35),
      titleSmall: body(13, FontWeight.w600, height: 1.3, spacing: 0.1),
      bodyLarge: body(15.5, FontWeight.w400),
      bodyMedium: body(13.5, FontWeight.w400),
      bodySmall: body(12, FontWeight.w400, color: p.muted),
      labelLarge: body(13.5, FontWeight.w600, spacing: 0.2),
      labelMedium: body(11.5, FontWeight.w600, spacing: 0.3),
      labelSmall: body(10.5, FontWeight.w700, spacing: 1.6),
    );
  }

  static ThemeData _build(Brightness brightness, PonomarPalette p) {
    final isLight = brightness == Brightness.light;
    final textTheme = _textTheme(p);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      primaryContainer: isLight ? const Color(0xFFEFD9CE) : const Color(0xFF3E2A22),
      onPrimaryContainer: p.ink,
      secondary: p.gold,
      onSecondary: isLight ? const Color(0xFF2E2408) : const Color(0xFF241C06),
      secondaryContainer: isLight ? const Color(0xFFEFE3C0) : const Color(0xFF39301C),
      onSecondaryContainer: p.ink,
      tertiary: p.feast,
      onTertiary: p.onAccent,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.ink,
      surfaceContainerHighest: p.surfaceAlt,
      onSurfaceVariant: p.muted,
      outline: p.border,
      outlineVariant: p.border,
      shadow: p.shadow,
      scrim: Colors.black,
      inverseSurface: p.ink,
      onInverseSurface: p.parchment,
      inversePrimary: p.gold,
    );

    final radius = BorderRadius.circular(18);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: bodyFont,
      fontFamilyFallback: _fallback,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.parchment,
      canvasColor: p.parchment,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: [p],
      visualDensity: VisualDensity.adaptivePlatformDensity,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: p.ink, size: 22),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: p.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: p.border),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.parchment,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: p.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          elevation: 0,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.accent,
          side: BorderSide(color: p.border),
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: p.ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceAlt,
        hintStyle: textTheme.bodyMedium?.copyWith(color: p.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.muted,
        textColor: p.ink,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: p.parchment),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(p.muted.withValues(alpha: 0.5)),
        radius: const Radius.circular(8),
        thickness: const WidgetStatePropertyAll(6),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: p.ink,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: p.parchment),
      ),
    );
  }
}
