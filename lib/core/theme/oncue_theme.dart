import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

/// Semantic color tokens aligned with `oncue-core/core/clients/web/src/index.css`.
abstract final class OnCueTokens {
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;

  static const double radiusSm = 8;
  static const double radiusMd = 10;
  static const double radiusLg = 12;
  static const double radiusXl = 14;
  static const double radiusPill = 999;

  static const double maxContentWidth = 980;
  static const double breakpointMobile = 640;
  static const double breakpointTablet = 900;
  static const double breakpointDesktop = 1120;
}

@immutable
class OnCueColors extends ThemeExtension<OnCueColors> {
  const OnCueColors({
    required this.sidebar,
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.hair,
    required this.hairStrong,
    required this.ink,
    required this.inkSec,
    required this.inkMuted,
    required this.inkFaint,
    required this.brand,
    required this.brandHover,
    required this.brandSoft,
    required this.brandBorder,
    required this.confirm,
    required this.confirmSoft,
    required this.ready,
    required this.readySoft,
    required this.warn,
    required this.warnSoft,
    required this.personal,
    required this.personalSoft,
    required this.danger,
    required this.dangerSoft,
  });

  final Color sidebar;
  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color hair;
  final Color hairStrong;
  final Color ink;
  final Color inkSec;
  final Color inkMuted;
  final Color inkFaint;
  final Color brand;
  final Color brandHover;
  final Color brandSoft;
  final Color brandBorder;
  final Color confirm;
  final Color confirmSoft;
  final Color ready;
  final Color readySoft;
  final Color warn;
  final Color warnSoft;
  final Color personal;
  final Color personalSoft;
  final Color danger;
  final Color dangerSoft;

  Color get warnBorder => warn.withValues(alpha: 0.35);
  Color get dangerBorder => danger.withValues(alpha: 0.3);
  Color get confirmBorder => confirm.withValues(alpha: 0.3);
  Color get readyBorder => ready.withValues(alpha: 0.35);
  Color get personalBorder => personal.withValues(alpha: 0.35);

  /// Keep small workspace labels readable without changing their color markers.
  Color accentText(Color accent) {
    if (!OnCueTextStyles.isDesktop) return accent;
    final dark = surface.computeLuminance() < 0.5;
    final luminance = accent.computeLuminance();
    if (dark && luminance < 0.24) return Color.lerp(accent, ink, 0.5)!;
    if (!dark && luminance > 0.18) return Color.lerp(accent, ink, 0.6)!;
    return accent;
  }

  static const light = OnCueColors(
    sidebar: Color(0xFFF1F5F9),
    canvas: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF4F7FA),
    hair: Color(0xFFE2E8F0),
    hairStrong: Color(0xFFCBD5E1),
    ink: Color(0xFF0F172A),
    inkSec: Color(0xFF475569),
    inkMuted: Color(0xFF64748B),
    inkFaint: Color(0xFF64748B),
    brand: Color(0xFF0E7490),
    brandHover: Color(0xFF155E75),
    brandSoft: Color(0xFFECFEFF),
    brandBorder: Color(0xFFA5F3FC),
    confirm: Color(0xFF3B5BDB),
    confirmSoft: Color(0xFFEEF2FF),
    ready: Color(0xFF157347),
    readySoft: Color(0xFFECFDF5),
    warn: Color(0xFFB45309),
    warnSoft: Color(0xFFFFFBEB),
    personal: Color(0xFF7C3AED),
    personalSoft: Color(0xFFF5F3FF),
    danger: Color(0xFFBE123C),
    dangerSoft: Color(0xFFFFF1F2),
  );

  static const dark = OnCueColors(
    sidebar: Color(0xFF0F172A),
    canvas: Color(0xFF0B1120),
    surface: Color(0xFF111827),
    surfaceSubtle: Color(0xFF1E293B),
    hair: Color(0xFF1E293B),
    hairStrong: Color(0xFF334155),
    ink: Color(0xFFF1F5F9),
    inkSec: Color(0xFFCBD5E1),
    inkMuted: Color(0xFF94A3B8),
    inkFaint: Color(0xFF94A3B8),
    brand: Color(0xFF22D3EE),
    brandHover: Color(0xFF06B6D4),
    brandSoft: Color(0xFF083344),
    brandBorder: Color(0xFF155E75),
    confirm: Color(0xFF818CF8),
    confirmSoft: Color(0xFF1E1B4B),
    ready: Color(0xFF34D399),
    readySoft: Color(0xFF064E3B),
    warn: Color(0xFFFBBF24),
    warnSoft: Color(0xFF451A03),
    personal: Color(0xFFA78BFA),
    personalSoft: Color(0xFF2E1065),
    danger: Color(0xFFFB7185),
    dangerSoft: Color(0xFF4C0519),
  );

  @override
  OnCueColors copyWith({
    Color? sidebar,
    Color? canvas,
    Color? surface,
    Color? surfaceSubtle,
    Color? hair,
    Color? hairStrong,
    Color? ink,
    Color? inkSec,
    Color? inkMuted,
    Color? inkFaint,
    Color? brand,
    Color? brandHover,
    Color? brandSoft,
    Color? brandBorder,
    Color? confirm,
    Color? confirmSoft,
    Color? ready,
    Color? readySoft,
    Color? warn,
    Color? warnSoft,
    Color? personal,
    Color? personalSoft,
    Color? danger,
    Color? dangerSoft,
  }) {
    return OnCueColors(
      sidebar: sidebar ?? this.sidebar,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      hair: hair ?? this.hair,
      hairStrong: hairStrong ?? this.hairStrong,
      ink: ink ?? this.ink,
      inkSec: inkSec ?? this.inkSec,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      brand: brand ?? this.brand,
      brandHover: brandHover ?? this.brandHover,
      brandSoft: brandSoft ?? this.brandSoft,
      brandBorder: brandBorder ?? this.brandBorder,
      confirm: confirm ?? this.confirm,
      confirmSoft: confirmSoft ?? this.confirmSoft,
      ready: ready ?? this.ready,
      readySoft: readySoft ?? this.readySoft,
      warn: warn ?? this.warn,
      warnSoft: warnSoft ?? this.warnSoft,
      personal: personal ?? this.personal,
      personalSoft: personalSoft ?? this.personalSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
    );
  }

  @override
  OnCueColors lerp(ThemeExtension<OnCueColors>? other, double t) {
    if (other is! OnCueColors) return this;
    return OnCueColors(
      sidebar: Color.lerp(sidebar, other.sidebar, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      hair: Color.lerp(hair, other.hair, t)!,
      hairStrong: Color.lerp(hairStrong, other.hairStrong, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSec: Color.lerp(inkSec, other.inkSec, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandHover: Color.lerp(brandHover, other.brandHover, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      brandBorder: Color.lerp(brandBorder, other.brandBorder, t)!,
      confirm: Color.lerp(confirm, other.confirm, t)!,
      confirmSoft: Color.lerp(confirmSoft, other.confirmSoft, t)!,
      ready: Color.lerp(ready, other.ready, t)!,
      readySoft: Color.lerp(readySoft, other.readySoft, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      warnSoft: Color.lerp(warnSoft, other.warnSoft, t)!,
      personal: Color.lerp(personal, other.personal, t)!,
      personalSoft: Color.lerp(personalSoft, other.personalSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
    );
  }
}

extension OnCueThemeContext on BuildContext {
  OnCueColors get oncueColors =>
      Theme.of(this).extension<OnCueColors>() ?? OnCueColors.light;
}

abstract final class OnCueTextStyles {
  // Keep typography stable when a desktop window narrows or a tablet rotates.
  static bool get isDesktop =>
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.macOS;

  /// True on desktop OS (Windows/macOS, regardless of window width) or on
  /// tablet/wide viewports (`>= 720dp`) on mobile OS. Use this for component
  /// layout form; keep [isDesktop] for OS/input-modality specifics.
  static bool isDesktopLayout(BuildContext context) =>
      isDesktop || MediaQuery.sizeOf(context).width >= 720;

  static FontWeight get headingWeight =>
      isDesktop ? FontWeight.w600 : FontWeight.w700;
  static FontWeight get emphasisWeight =>
      isDesktop ? FontWeight.w500 : FontWeight.w600;
  static FontWeight get labelWeight =>
      isDesktop ? FontWeight.w400 : FontWeight.w500;

  static const _desktopFallback = [
    'Noto Sans SC',
    'PingFang SC',
    'Hiragino Sans GB',
    'Microsoft YaHei',
  ];

  static TextStyle monoNum(TextStyle base) => base.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
    fontFamily: switch (defaultTargetPlatform) {
      TargetPlatform.windows => 'Consolas',
      TargetPlatform.macOS => 'Menlo',
      _ => null,
    },
    fontFamilyFallback: isDesktop
        ? _desktopFallback
        : const ['JetBrains Mono', 'SF Mono', 'Consolas', 'monospace'],
  );

  static TextStyle sectionTitle(OnCueColors c) =>
      TextStyle(fontSize: 13, fontWeight: headingWeight, color: c.ink);

  static TextStyle listTitle(OnCueColors c) => TextStyle(
    fontSize: isDesktop ? 13 : 14,
    fontWeight: headingWeight,
    color: c.ink,
  );

  static TextStyle cardTitle(OnCueColors c) =>
      TextStyle(fontSize: 15, fontWeight: headingWeight, color: c.ink);

  static TextStyle bodyMuted(OnCueColors c) =>
      TextStyle(fontSize: 12, color: c.inkMuted);

  static TextStyle pillLabel(Color color) =>
      TextStyle(fontSize: 11, fontWeight: emphasisWeight, color: color);
}

class OnCueTheme {
  static ThemeData light() => _buildTheme(Brightness.light, OnCueColors.light);

  static ThemeData dark() => _buildTheme(Brightness.dark, OnCueColors.dark);

  static ThemeData _buildTheme(Brightness brightness, OnCueColors c) {
    final isDark = brightness == Brightness.dark;
    final desktop = OnCueTextStyles.isDesktop;
    final family = switch (defaultTargetPlatform) {
      TargetPlatform.windows => 'Segoe UI',
      TargetPlatform.macOS => '.AppleSystemUIFont',
      _ => null,
    };
    final fallback = desktop ? OnCueTextStyles._desktopFallback : null;
    // Material buttons and list tiles can replace the inherited text style.
    TextStyle controlStyle(double size, FontWeight? weight, [Color? color]) =>
        TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          fontWeight: weight,
          color: color,
        );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: c.brand,
      onPrimary: isDark ? const Color(0xFF06202B) : Colors.white,
      secondary: c.ink,
      onSecondary: isDark ? c.canvas : Colors.white,
      secondaryContainer: c.brandSoft,
      onSecondaryContainer: c.brand,
      error: c.danger,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.inkSec,
      outline: c.hairStrong,
      outlineVariant: c.hair,
      surfaceContainerLowest: c.surface,
      surfaceContainerLow: c.canvas,
      surfaceContainer: c.surfaceSubtle,
      surfaceContainerHigh: c.sidebar,
      surfaceContainerHighest: c.hair,
    );

    final textTheme = TextTheme(
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: OnCueTextStyles.headingWeight,
        color: c.ink,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: OnCueTextStyles.headingWeight,
        color: c.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 13,
        fontWeight: OnCueTextStyles.labelWeight,
        color: c.ink,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: OnCueTextStyles.emphasisWeight,
        color: c.ink,
      ),
      bodyLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: c.ink,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: c.ink,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: c.inkSec,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: OnCueTextStyles.labelWeight,
        color: c.ink,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: OnCueTextStyles.labelWeight,
        color: c.inkSec,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: OnCueTextStyles.labelWeight,
        color: c.inkMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: family,
      fontFamilyFallback: fallback,
      textTheme: textTheme,
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      dividerColor: c.hair,
      dividerTheme: DividerThemeData(color: c.hair, thickness: 1, space: 1),
      extensions: [c],
      appBarTheme: AppBarTheme(
        toolbarHeight: desktop ? 50 : null,
        titleTextStyle: desktop
            ? controlStyle(15, OnCueTextStyles.headingWeight, c.ink)
            : null,
        centerTitle: desktop ? false : null,
        backgroundColor: c.surface,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: c.hair)),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.hair),
        ),
      ),
      dialogTheme: DialogThemeData(
        titleTextStyle: desktop
            ? controlStyle(15, OnCueTextStyles.headingWeight, c.ink)
            : null,
        contentTextStyle: desktop
            ? controlStyle(13, OnCueTextStyles.labelWeight, c.inkSec)
            : null,
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.hair),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.hair),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        trackOutlineWidth: WidgetStateProperty.all(0),
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          final disabled = states.contains(WidgetState.disabled);
          if (selected) {
            return disabled ? c.brand.withValues(alpha: 0.45) : c.brand;
          }
          return isDark ? c.hairStrong : const Color(0xFFCBD5E1);
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
          textStyle: WidgetStateProperty.all(
            controlStyle(12, OnCueTextStyles.labelWeight),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          side: WidgetStateProperty.all(BorderSide(color: c.hairStrong)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected)
                ? c.brandSoft
                : c.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected) ? c.brand : c.inkSec;
          }),
        ),
      ),
      listTileTheme: ListTileThemeData(
        dense: true,
        visualDensity: VisualDensity.compact,
        titleTextStyle: controlStyle(13, OnCueTextStyles.emphasisWeight, c.ink),
        subtitleTextStyle: controlStyle(11.5, null, c.inkMuted),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.brand,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: isDark ? c.sidebar : c.surface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: desktop ? 10 : 12,
          vertical: desktop ? 8 : 10,
        ),
        labelStyle: TextStyle(color: c.inkSec, fontSize: 12.5),
        floatingLabelStyle: TextStyle(
          color: c.brand,
          fontSize: 12,
          fontWeight: OnCueTextStyles.labelWeight,
        ),
        hintStyle: TextStyle(color: c.inkFaint, fontSize: 12.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: c.hairStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: desktop ? c.hair : c.hairStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: c.brand, width: 1.5),
        ),
      ),
      textButtonTheme: desktop
          ? TextButtonThemeData(
              style: TextButton.styleFrom(
                textStyle: controlStyle(12, OnCueTextStyles.emphasisWeight),
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            )
          : null,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? const Color(0xFF0E7490) : c.brand,
          foregroundColor: Colors.white,
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: controlStyle(
            desktop ? 12 : 13,
            OnCueTextStyles.emphasisWeight,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          side: BorderSide(color: desktop ? c.hair : c.hairStrong),
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          textStyle: controlStyle(
            desktop ? 12 : 13,
            OnCueTextStyles.labelWeight,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceSubtle,
        selectedColor: c.brandSoft,
        checkmarkColor: c.brand,
        side: BorderSide(color: c.hair),
        labelStyle: controlStyle(12, null, c.inkSec),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.brandSoft,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return IconThemeData(color: active ? c.brand : c.inkMuted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final active = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: active
                ? OnCueTextStyles.emphasisWeight
                : OnCueTextStyles.labelWeight,
            color: active ? c.brand : c.inkMuted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF0F172A),
        contentTextStyle: const TextStyle(
          color: Color(0xFFF8FAFC),
          fontSize: 13,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

Color parseHexColor(String? hex, {Color fallback = const Color(0xFF0E7490)}) {
  if (hex == null || hex.trim().isEmpty) return fallback;
  var clean = hex.trim().replaceFirst('#', '');
  if (clean.length == 6) {
    clean = 'FF$clean';
  }
  if (clean.length != 8) return fallback;
  final parsed = int.tryParse(clean, radix: 16);
  return parsed == null ? fallback : Color(parsed);
}
