import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Visual tokens inspired by housesofbandra.com:
/// Warm cream paper canvas (or warm espresso dark canvas), crisp borders,
/// hard offset shadows, marigold & coral accents, and
/// Fraunces / Bricolage Grotesque / Plus Jakarta Sans typography.
abstract final class BandraColors {
  static const cream = Color(0xFFFFFDF6);
  static const paper = Color(0xFFFFFFFF);
  static const parchment = Color(0xFFFEF9EE);
  static const warmBeige = Color(0xFFFAF5EE);
  static const butterLight = Color(0xFFFFF8E7);
  static const butter = Color(0xFFFEF08A);

  static const ink = Color(0xFF18181B);
  static const inkSoft = Color(0xFF3F3F46);
  static const muted = Color(0xFF6B655D);

  static const marigold = Color(0xFFFFD15C);
  static const marigoldSoft = Color(0xFFFCD34D);
  static const coral = Color(0xFFFF5A36);
  static const coralSoft = Color(0xFFFF6B4A);
  static const peachDot = Color(0xFFFDBA74);
  static const peachBg = Color(0xFFFFEDD5);
  static const orangeBg = Color(0xFFFFF7ED);

  static const cobalt = Color(0xFF2563EB);
  static const cobaltBg = Color(0xFFDBEAFE);
  static const emerald = Color(0xFF16A34A);
  static const emeraldBg = Color(0xFFDCFCE7);
  static const violet = Color(0xFF7C3AED);
  static const violetBg = Color(0xFFF3E8FF);
  static const rose = Color(0xFFE11D48);
  static const roseBg = Color(0xFFFFE4E6);
  static const cyan = Color(0xFF0891B2);
  static const cyanBg = Color(0xFFCFFAFE);

  // Warm espresso dark mode surfaces
  static const darkCanvas = Color(0xFF161310);
  static const darkSurface = Color(0xFF221E19);
  static const darkSurfaceAlt = Color(0xFF2C2620);
  static const darkChrome = Color(0xFF1C1814);
  static const darkText = Color(0xFFFFF8E7);
  static const darkMuted = Color(0xFFB8AEA0);
  static const darkBorder = Color(0xFFE8DFCE);
  static const darkShadow = Color(0xFF070605);
}

/// Adaptive light/dark palette tokens used by widgets.
class BandraPalette {
  const BandraPalette({
    required this.isDark,
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceWarm,
    required this.chrome,
    required this.text,
    required this.textSoft,
    required this.muted,
    required this.border,
    required this.shadow,
    required this.dotColor,
    required this.bannerBg,
    required this.monthCardBg,
    required this.dayCardBg,
    required this.selectedCardBg,
  });

  final bool isDark;
  final Color canvas;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceWarm;
  final Color chrome;
  final Color text;
  final Color textSoft;
  final Color muted;
  final Color border;
  final Color shadow;
  final Color dotColor;
  final Color bannerBg;
  final Color monthCardBg;
  final Color dayCardBg;
  final Color selectedCardBg;

  static const light = BandraPalette(
    isDark: false,
    canvas: BandraColors.cream,
    surface: BandraColors.paper,
    surfaceAlt: BandraColors.warmBeige,
    surfaceWarm: BandraColors.butterLight,
    chrome: BandraColors.butterLight,
    text: BandraColors.ink,
    textSoft: BandraColors.inkSoft,
    muted: BandraColors.muted,
    border: BandraColors.ink,
    shadow: BandraColors.ink,
    dotColor: Color(0x6BFDBA74),
    bannerBg: BandraColors.orangeBg,
    monthCardBg: Color(0x8CF3E8FF),
    dayCardBg: BandraColors.butterLight,
    selectedCardBg: BandraColors.butter,
  );

  static const dark = BandraPalette(
    isDark: true,
    canvas: BandraColors.darkCanvas,
    surface: BandraColors.darkSurface,
    surfaceAlt: BandraColors.darkSurfaceAlt,
    surfaceWarm: Color(0xFF2B241B),
    chrome: BandraColors.darkChrome,
    text: BandraColors.darkText,
    textSoft: Color(0xFFDCD3C4),
    muted: BandraColors.darkMuted,
    border: BandraColors.darkBorder,
    shadow: BandraColors.darkShadow,
    dotColor: Color(0x22FDBA74),
    bannerBg: Color(0xFF2C2017),
    monthCardBg: Color(0xFF2B2135),
    dayCardBg: Color(0xFF2A241A),
    selectedCardBg: Color(0xFF3A3118),
  );

  static BandraPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

BoxDecoration bandraBox({
  Color color = BandraColors.paper,
  double radius = 18,
  double borderWidth = 2,
  double shadowOffset = 4,
  Color borderColor = BandraColors.ink,
  Color shadowColor = BandraColors.ink,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: borderWidth),
    boxShadow: shadowOffset > 0
        ? [
            BoxShadow(
              color: shadowColor,
              offset: Offset(shadowOffset, shadowOffset),
              blurRadius: 0,
            ),
          ]
        : null,
  );
}

/// Editorial display serif style (Fraunces) for hero numbers and dates.
TextStyle frauncesStyle({
  double fontSize = 24,
  FontWeight fontWeight = FontWeight.w700,
  FontStyle fontStyle = FontStyle.normal,
  Color? color,
  double? letterSpacing,
  double? height,
}) {
  return GoogleFonts.fraunces(
    fontSize: fontSize,
    fontWeight: fontWeight,
    fontStyle: fontStyle,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );
}

/// Bold quirky grotesque style (Bricolage Grotesque) for titles & labels.
TextStyle bricolageStyle({
  double fontSize = 16,
  FontWeight fontWeight = FontWeight.w700,
  Color? color,
  double? letterSpacing,
}) {
  return GoogleFonts.bricolageGrotesque(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );
}

/// Clean body style (Plus Jakarta Sans).
TextStyle jakartaStyle({
  double fontSize = 14,
  FontWeight fontWeight = FontWeight.w500,
  Color? color,
  TextDecoration? decoration,
  FontStyle? fontStyle,
}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    decoration: decoration,
    fontStyle: fontStyle,
  );
}

ThemeData _buildTheme(BandraPalette p) {
  final brightness = p.isDark ? Brightness.dark : Brightness.light;
  final baseText = GoogleFonts.plusJakartaSansTextTheme().apply(
    bodyColor: p.text,
    displayColor: p.text,
  );

  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.isDark ? BandraColors.marigold : BandraColors.ink,
    onPrimary: BandraColors.ink,
    primaryContainer: BandraColors.marigold,
    onPrimaryContainer: BandraColors.ink,
    secondary: BandraColors.coral,
    onSecondary: Colors.white,
    secondaryContainer: p.isDark ? const Color(0xFF3A281D) : BandraColors.peachBg,
    onSecondaryContainer: p.text,
    tertiary: BandraColors.violet,
    onTertiary: Colors.white,
    tertiaryContainer: p.isDark ? const Color(0xFF2D213A) : BandraColors.violetBg,
    onTertiaryContainer: p.text,
    error: BandraColors.rose,
    onError: Colors.white,
    surface: p.canvas,
    onSurface: p.text,
    surfaceContainerLow: p.surface,
    surfaceContainerHighest: p.surfaceAlt,
    onSurfaceVariant: p.muted,
    outline: p.border,
    outlineVariant: p.isDark ? const Color(0xFF4A4239) : const Color(0xFFD6CFC2),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.canvas,
    textTheme: baseText.copyWith(
      displaySmall:
          frauncesStyle(fontSize: 34, fontWeight: FontWeight.w800, color: p.text),
      headlineMedium:
          frauncesStyle(fontSize: 28, fontWeight: FontWeight.w800, color: p.text),
      headlineSmall:
          bricolageStyle(fontSize: 22, fontWeight: FontWeight.w800, color: p.text),
      titleLarge:
          bricolageStyle(fontSize: 20, fontWeight: FontWeight.w800, color: p.text),
      titleMedium:
          bricolageStyle(fontSize: 16, fontWeight: FontWeight.w700, color: p.text),
      titleSmall: bricolageStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        color: p.text,
      ),
      labelLarge: bricolageStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: p.text,
      ),
      labelSmall: jakartaStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: p.muted,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvas,
      foregroundColor: p.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: bricolageStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: p.text,
      ),
      shape: Border(
        bottom: BorderSide(color: p.border, width: 2),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: p.border.withValues(alpha: p.isDark ? 0.35 : 1.0),
      thickness: 1.5,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: BandraColors.coral,
      linearTrackColor: p.surfaceAlt,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: BandraColors.marigold,
      labelStyle: jakartaStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: p.text,
      ),
      secondaryLabelStyle: jakartaStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: BandraColors.ink,
      ),
      side: BorderSide(color: p.border, width: 1.6),
      shape: const StadiumBorder(),
      checkmarkColor: BandraColors.ink,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BandraColors.marigold;
          }
          return p.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BandraColors.ink;
          }
          return p.text;
        }),
        side: WidgetStatePropertyAll(
          BorderSide(color: p.border, width: 1.8),
        ),
        textStyle: WidgetStatePropertyAll(
          jakartaStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BandraColors.coral,
        foregroundColor: Colors.white,
        textStyle: bricolageStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
        side: BorderSide(color: p.border, width: 2),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.text,
        backgroundColor: p.surface,
        textStyle: bricolageStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: p.text,
        ),
        side: BorderSide(color: p.border, width: 1.8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.text,
        textStyle: bricolageStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: p.text,
        ),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return BandraColors.emerald;
        }
        return p.surface;
      }),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      side: BorderSide(color: p.border, width: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(BandraColors.ink),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return BandraColors.marigold;
        }
        return p.surfaceAlt;
      }),
      trackOutlineColor: WidgetStatePropertyAll(p.border),
      trackOutlineWidth: const WidgetStatePropertyAll(2),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.chrome,
      indicatorColor: BandraColors.marigold,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: const BorderSide(color: BandraColors.ink, width: 1.8),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return bricolageStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
          color: p.text,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? BandraColors.ink : p.textSoft);
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: p.chrome,
      indicatorColor: BandraColors.marigold,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: const BorderSide(color: BandraColors.ink, width: 1.8),
      ),
      selectedLabelTextStyle:
          bricolageStyle(fontSize: 12, fontWeight: FontWeight.w800, color: p.text),
      unselectedLabelTextStyle: bricolageStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: p.textSoft,
      ),
      selectedIconTheme: const IconThemeData(color: BandraColors.ink),
      unselectedIconTheme: IconThemeData(color: p.textSoft),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.canvas,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: p.border, width: 2.2),
      ),
      titleTextStyle: bricolageStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: p.text,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.canvas,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: p.border, width: 2.2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.isDark ? BandraColors.marigold : BandraColors.ink,
      contentTextStyle: jakartaStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: p.isDark ? BandraColors.ink : BandraColors.marigold,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: p.isDark ? BandraColors.ink : BandraColors.marigold,
          width: 1.5,
        ),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      labelStyle: jakartaStyle(color: p.muted, fontWeight: FontWeight.w600),
      hintStyle: jakartaStyle(color: p.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.border, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: p.border, width: 1.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: BandraColors.coral, width: 2.2),
      ),
    ),
  );
}

ThemeData buildBandraTheme() => _buildTheme(BandraPalette.light);
ThemeData buildBandraDarkTheme() => _buildTheme(BandraPalette.dark);

/// Subtle warm dot-grid paper backdrop matching housesofbandra.com.
class DottedPaperBackground extends StatelessWidget {
  const DottedPaperBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    return CustomPaint(
      painter: _DotGridPainter(bg: p.canvas, dot: p.dotColor),
      child: child,
    );
  }
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter({required this.bg, required this.dot});

  final Color bg;
  final Color dot;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    final paint = Paint()
      ..color = dot
      ..style = PaintingStyle.fill;
    const spacing = 26.0;
    const radius = 1.4;
    for (double y = spacing / 2; y < size.height; y += spacing) {
      for (double x = spacing / 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.bg != bg || oldDelegate.dot != dot;
}

/// Dashed-border scrapbook card for empty states & pre-course notices.
class BandraDashedCard extends StatelessWidget {
  const BandraDashedCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = BandraPalette.of(context);
    return CustomPaint(
      painter: _DashedBorderPainter(radius: radius, color: p.border),
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? p.surfaceWarm,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.radius, required this.color});

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 7.0;
    const dashSpace = 5.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.color != color;
}
