import 'package:flutter/material.dart';

/// Configuration and styling for the Apple-inspired Liquid Glass material.
class GlassThemeData {
  final double blurSigma;
  final double dockOpacity;
  final Color accentColor;
  final double elasticity;
  final bool enableHaptics;
  final bool isDark;

  const GlassThemeData({
    this.blurSigma = 26.0,
    this.dockOpacity = 0.58,
    this.accentColor = const Color(0xFF007AFF), // Apple System Blue
    this.elasticity = 1.0,
    this.enableHaptics = true,
    this.isDark = false,
  });

  GlassThemeData copyWith({
    double? blurSigma,
    double? dockOpacity,
    Color? accentColor,
    double? elasticity,
    bool? enableHaptics,
    bool? isDark,
  }) {
    return GlassThemeData(
      blurSigma: blurSigma ?? this.blurSigma,
      dockOpacity: dockOpacity ?? this.dockOpacity,
      accentColor: accentColor ?? this.accentColor,
      elasticity: elasticity ?? this.elasticity,
      enableHaptics: enableHaptics ?? this.enableHaptics,
      isDark: isDark ?? this.isDark,
    );
  }

  // --- Dock Colors ---

  Color get dockBackgroundTop => isDark
      ? const Color(0xFF2C2C2E).withValues(alpha: dockOpacity * 0.95)
      : Colors.white.withValues(alpha: dockOpacity * 1.15);

  Color get dockBackgroundBottom => isDark
      ? const Color(0xFF141416).withValues(alpha: dockOpacity * 0.85)
      : Colors.white.withValues(alpha: dockOpacity * 0.70);

  Color get dockBorderTop => isDark
      ? Colors.white.withValues(alpha: 0.28)
      : Colors.white.withValues(alpha: 0.85);

  Color get dockBorderBottom => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.white.withValues(alpha: 0.25);

  Color get dockInnerBevel => isDark
      ? Colors.white.withValues(alpha: 0.12)
      : Colors.white.withValues(alpha: 0.45);

  Color get dockShadowColor => isDark
      ? Colors.black.withValues(alpha: 0.45)
      : const Color(0xFF0A1020).withValues(alpha: 0.16);

  // --- Indicator (Liquid Glass Lens) Colors ---

  Color get indicatorBackgroundTop => isDark
      ? const Color(0xFF3A3A3C).withValues(alpha: 0.85)
      : Colors.white.withValues(alpha: 0.96);

  Color get indicatorBackgroundBottom => isDark
      ? const Color(0xFF242426).withValues(alpha: 0.65)
      : Colors.white.withValues(alpha: 0.88);

  Color get indicatorBorderTop => isDark
      ? Colors.white.withValues(alpha: 0.45)
      : Colors.white.withValues(alpha: 0.95);

  Color get indicatorBorderBottom => isDark
      ? Colors.white.withValues(alpha: 0.15)
      : Colors.white.withValues(alpha: 0.35);

  Color get indicatorGlow => accentColor.withValues(alpha: isDark ? 0.30 : 0.18);

  Color get indicatorShadow => isDark
      ? Colors.black.withValues(alpha: 0.50)
      : const Color(0xFF002244).withValues(alpha: 0.08);

  // --- Icon Colors ---

  Color get inactiveIconColor => isDark
      ? const Color(0xFF8E8E93).withValues(alpha: 0.85)
      : const Color(0xFF636366).withValues(alpha: 0.80);

  Color get activeIconColor => isDark
      ? (accentColor == const Color(0xFF007AFF) ? Colors.white : accentColor)
      : accentColor;

  Color get activeLabelColor => isDark ? Colors.white : accentColor;

  Color get inactiveLabelColor => isDark
      ? const Color(0xFF8E8E93).withValues(alpha: 0.70)
      : const Color(0xFF8E8E93);
}

/// InheritedWidget to provide and listen to GlassThemeData down the tree.
class GlassTheme extends InheritedWidget {
  final GlassThemeData data;

  const GlassTheme({
    super.key,
    required this.data,
    required super.child,
  });

  static GlassThemeData of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<GlassTheme>();
    return result?.data ?? const GlassThemeData();
  }

  @override
  bool updateShouldNotify(GlassTheme oldWidget) => data != oldWidget.data;
}
