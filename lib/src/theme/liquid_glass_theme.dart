import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Complete visual styling, material properties, and color palette for [LiquidGlassNavBar].
class LiquidGlassThemeData {
  /// Theme mode controlling how light or dark appearance is selected.
  ///
  /// Defaults to [ThemeMode.system], which automatically follows the device's
  /// current system brightness (or ambient app theme brightness) and updates
  /// dynamically if the system appearance changes while the app is running.
  final ThemeMode themeMode;

  /// Explicit appearance brightness override.
  ///
  /// When non-null, overrides [themeMode]. Prefer using [themeMode] or the
  /// [LiquidGlassThemeData.light], [LiquidGlassThemeData.dark], and
  /// [LiquidGlassThemeData.system] constructors.
  final Brightness? brightness;

  /// Whether to render optical background blur via [BackdropFilter].
  ///
  /// Set to false to disable blur for low-power or older devices while preserving
  /// the translucent glass gradient fills.
  final bool enableBlur;

  /// Gaussian blur intensity (sigma radius) applied to the underlying background.
  ///
  /// Defaults to 26.0. Ignored if [enableBlur] is false. Must be non-negative.
  final double blurSigma;

  /// Translucency opacity of the floating dock background fill (0.0 to 1.0).
  ///
  /// - 0.0: Completely transparent (only rim highlights, blur, and shadows are visible).
  /// - 1.0: Solid, non-translucent dock.
  /// Defaults to 0.58.
  final double dockOpacity;

  /// Opacity of the active liquid glass selection indicator lens (0.0 to 1.0).
  ///
  /// Defaults to 0.92.
  final double lensOpacity;

  /// Optional base background tint color for the outer glass dock.
  ///
  /// Combined with [dockOpacity] to produce the dock's vertical glass gradient.
  /// Ignored if [dockGradient] is provided.
  final Color? dockBackgroundColor;

  /// Optional base fill color for the active liquid glass selection lens.
  ///
  /// Combined with [lensOpacity]. If null, adapts automatically to light/dark appearance.
  final Color? lensColor;

  /// Accent highlight color used for active glow bloom and reflections.
  ///
  /// Defaults to Apple System Blue (`Color(0xFF007AFF)`).
  final Color accentColor;

  /// Color of the active navigation icon. If null, uses [accentColor] (light) or white (dark).
  final Color? activeIconColor;

  /// Color of inactive navigation icons.
  final Color? inactiveIconColor;

  /// Color of the active text label.
  final Color? activeLabelColor;

  /// Color of inactive text labels.
  final Color? inactiveLabelColor;

  /// Base text style for navigation labels.
  final TextStyle? labelTextStyle;

  /// Text style for active navigation labels.
  final TextStyle? activeLabelTextStyle;

  /// Background color of notification badges. Defaults to Apple System Red (`Color(0xFFFF3B30)`).
  final Color? badgeColor;

  /// Text color of notification badges. Defaults to white.
  final Color? badgeTextColor;

  /// Custom dock drop shadow color override.
  final Color? dockShadowColor;

  /// Custom lens contact shadow color override.
  final Color? lensShadowColor;

  /// Custom gradient override for the dock fill.
  final Gradient? dockGradient;

  const LiquidGlassThemeData({
    this.themeMode = ThemeMode.system,
    this.brightness,
    this.enableBlur = true,
    this.blurSigma = 26.0,
    this.dockOpacity = 0.58,
    this.lensOpacity = 0.92,
    this.dockBackgroundColor,
    this.lensColor,
    this.accentColor = const Color(0xFF007AFF),
    this.activeIconColor,
    this.inactiveIconColor,
    this.activeLabelColor,
    this.inactiveLabelColor,
    this.labelTextStyle,
    this.activeLabelTextStyle,
    this.badgeColor,
    this.badgeTextColor,
    this.dockShadowColor,
    this.lensShadowColor,
    this.dockGradient,
  })  : assert(blurSigma >= 0.0, 'blurSigma must be non-negative.'),
        assert(
          dockOpacity >= 0.0 && dockOpacity <= 1.0,
          'dockOpacity must be between 0.0 and 1.0.',
        ),
        assert(
          lensOpacity >= 0.0 && lensOpacity <= 1.0,
          'lensOpacity must be between 0.0 and 1.0.',
        );

  /// System/adaptive appearance preset that follows the device's Light/Dark setting.
  factory LiquidGlassThemeData.system({
    Color accentColor = const Color(0xFF007AFF),
    double blurSigma = 26.0,
    double dockOpacity = 0.58,
    double lensOpacity = 0.92,
    bool enableBlur = true,
    Color? dockBackgroundColor,
    Color? lensColor,
    Color? activeIconColor,
    Color? inactiveIconColor,
    Color? activeLabelColor,
    Color? inactiveLabelColor,
    TextStyle? labelTextStyle,
    TextStyle? activeLabelTextStyle,
    Color? badgeColor,
    Color? badgeTextColor,
    Color? dockShadowColor,
    Color? lensShadowColor,
    Gradient? dockGradient,
  }) {
    return LiquidGlassThemeData(
      themeMode: ThemeMode.system,
      accentColor: accentColor,
      blurSigma: blurSigma,
      dockOpacity: dockOpacity,
      lensOpacity: lensOpacity,
      enableBlur: enableBlur,
      dockBackgroundColor: dockBackgroundColor,
      lensColor: lensColor,
      activeIconColor: activeIconColor,
      inactiveIconColor: inactiveIconColor,
      activeLabelColor: activeLabelColor,
      inactiveLabelColor: inactiveLabelColor,
      labelTextStyle: labelTextStyle,
      activeLabelTextStyle: activeLabelTextStyle,
      badgeColor: badgeColor,
      badgeTextColor: badgeTextColor,
      dockShadowColor: dockShadowColor,
      lensShadowColor: lensShadowColor,
      dockGradient: dockGradient,
    );
  }

  /// Light appearance preset.
  factory LiquidGlassThemeData.light({
    Color accentColor = const Color(0xFF007AFF),
    double blurSigma = 26.0,
    double dockOpacity = 0.58,
    double lensOpacity = 0.92,
    bool enableBlur = true,
    Color? dockBackgroundColor,
    Color? lensColor,
    Color? activeIconColor,
    Color? inactiveIconColor,
    Color? activeLabelColor,
    Color? inactiveLabelColor,
    TextStyle? labelTextStyle,
    TextStyle? activeLabelTextStyle,
    Color? badgeColor,
    Color? badgeTextColor,
    Color? dockShadowColor,
    Color? lensShadowColor,
    Gradient? dockGradient,
  }) {
    return LiquidGlassThemeData(
      themeMode: ThemeMode.light,
      accentColor: accentColor,
      blurSigma: blurSigma,
      dockOpacity: dockOpacity,
      lensOpacity: lensOpacity,
      enableBlur: enableBlur,
      dockBackgroundColor: dockBackgroundColor,
      lensColor: lensColor,
      activeIconColor: activeIconColor,
      inactiveIconColor: inactiveIconColor,
      activeLabelColor: activeLabelColor,
      inactiveLabelColor: inactiveLabelColor,
      labelTextStyle: labelTextStyle,
      activeLabelTextStyle: activeLabelTextStyle,
      badgeColor: badgeColor,
      badgeTextColor: badgeTextColor,
      dockShadowColor: dockShadowColor,
      lensShadowColor: lensShadowColor,
      dockGradient: dockGradient,
    );
  }

  /// Dark appearance preset.
  factory LiquidGlassThemeData.dark({
    Color accentColor = const Color(0xFF007AFF),
    double blurSigma = 26.0,
    double dockOpacity = 0.58,
    double lensOpacity = 0.92,
    bool enableBlur = true,
    Color? dockBackgroundColor,
    Color? lensColor,
    Color? activeIconColor,
    Color? inactiveIconColor,
    Color? activeLabelColor,
    Color? inactiveLabelColor,
    TextStyle? labelTextStyle,
    TextStyle? activeLabelTextStyle,
    Color? badgeColor,
    Color? badgeTextColor,
    Color? dockShadowColor,
    Color? lensShadowColor,
    Gradient? dockGradient,
  }) {
    return LiquidGlassThemeData(
      themeMode: ThemeMode.dark,
      accentColor: accentColor,
      blurSigma: blurSigma,
      dockOpacity: dockOpacity,
      lensOpacity: lensOpacity,
      enableBlur: enableBlur,
      dockBackgroundColor: dockBackgroundColor,
      lensColor: lensColor,
      activeIconColor: activeIconColor,
      inactiveIconColor: inactiveIconColor,
      activeLabelColor: activeLabelColor,
      inactiveLabelColor: inactiveLabelColor,
      labelTextStyle: labelTextStyle,
      activeLabelTextStyle: activeLabelTextStyle,
      badgeColor: badgeColor,
      badgeTextColor: badgeTextColor,
      dockShadowColor: dockShadowColor,
      lensShadowColor: lensShadowColor,
      dockGradient: dockGradient,
    );
  }

  /// Creates a copy of this theme with given fields replaced.
  LiquidGlassThemeData copyWith({
    ThemeMode? themeMode,
    Brightness? brightness,
    bool? enableBlur,
    double? blurSigma,
    double? dockOpacity,
    double? lensOpacity,
    Color? dockBackgroundColor,
    Color? lensColor,
    Color? accentColor,
    Color? activeIconColor,
    Color? inactiveIconColor,
    Color? activeLabelColor,
    Color? inactiveLabelColor,
    TextStyle? labelTextStyle,
    TextStyle? activeLabelTextStyle,
    Color? badgeColor,
    Color? badgeTextColor,
    Color? dockShadowColor,
    Color? lensShadowColor,
    Gradient? dockGradient,
  }) {
    return LiquidGlassThemeData(
      themeMode: themeMode ?? this.themeMode,
      brightness: brightness ?? this.brightness,
      enableBlur: enableBlur ?? this.enableBlur,
      blurSigma: blurSigma ?? this.blurSigma,
      dockOpacity: dockOpacity ?? this.dockOpacity,
      lensOpacity: lensOpacity ?? this.lensOpacity,
      dockBackgroundColor: dockBackgroundColor ?? this.dockBackgroundColor,
      lensColor: lensColor ?? this.lensColor,
      accentColor: accentColor ?? this.accentColor,
      activeIconColor: activeIconColor ?? this.activeIconColor,
      inactiveIconColor: inactiveIconColor ?? this.inactiveIconColor,
      activeLabelColor: activeLabelColor ?? this.activeLabelColor,
      inactiveLabelColor: inactiveLabelColor ?? this.inactiveLabelColor,
      labelTextStyle: labelTextStyle ?? this.labelTextStyle,
      activeLabelTextStyle: activeLabelTextStyle ?? this.activeLabelTextStyle,
      badgeColor: badgeColor ?? this.badgeColor,
      badgeTextColor: badgeTextColor ?? this.badgeTextColor,
      dockShadowColor: dockShadowColor ?? this.dockShadowColor,
      lensShadowColor: lensShadowColor ?? this.lensShadowColor,
      dockGradient: dockGradient ?? this.dockGradient,
    );
  }

  /// Resolves the effective theme based on [brightness], [themeMode], and [context].
  ///
  /// When [brightness] is null and [themeMode] is [ThemeMode.system], this subscribes
  /// to [MediaQuery.maybePlatformBrightnessOf] so the widget updates automatically
  /// whenever the device's Light/Dark appearance changes at runtime.
  LiquidGlassThemeData resolve(BuildContext context) {
    if (brightness != null) return this;
    final Brightness resolvedBrightness;
    switch (themeMode) {
      case ThemeMode.light:
        resolvedBrightness = Brightness.light;
      case ThemeMode.dark:
        resolvedBrightness = Brightness.dark;
      case ThemeMode.system:
        final platformBrightness =
            MediaQuery.maybePlatformBrightnessOf(context);
        if (platformBrightness == Brightness.dark) {
          resolvedBrightness = Brightness.dark;
        } else {
          resolvedBrightness = CupertinoTheme.maybeBrightnessOf(context) ??
              Theme.of(context).brightness;
        }
    }
    return copyWith(brightness: resolvedBrightness);
  }

  // --- Dynamic Computed Material Colors ---

  /// Whether this theme renders in dark mode.
  bool get isDark =>
      brightness == Brightness.dark ||
      (brightness == null && themeMode == ThemeMode.dark);

  Color get dockBackgroundTop {
    final base = dockBackgroundColor ??
        (isDark ? const Color(0xFF2C2C2E) : Colors.white);
    final alpha = (dockOpacity * (isDark ? 0.95 : 1.15)).clamp(0.0, 1.0);
    return base.withValues(alpha: alpha);
  }

  Color get dockBackgroundBottom {
    final base = dockBackgroundColor ??
        (isDark ? const Color(0xFF141416) : Colors.white);
    final alpha = (dockOpacity * (isDark ? 0.85 : 0.70)).clamp(0.0, 1.0);
    return base.withValues(alpha: alpha);
  }

  Color get dockBorderTop => isDark
      ? Colors.white.withValues(alpha: 0.28)
      : Colors.white.withValues(alpha: 0.85);

  Color get dockBorderBottom => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.white.withValues(alpha: 0.25);

  Color get dockInnerBevel => isDark
      ? Colors.white.withValues(alpha: 0.12)
      : Colors.white.withValues(alpha: 0.45);

  Color get resolvedDockShadowColor =>
      dockShadowColor ??
      (isDark
          ? Colors.black.withValues(alpha: 0.45)
          : const Color(0xFF0A1020).withValues(alpha: 0.16));

  Color get indicatorBackgroundTop {
    final base = lensColor ?? (isDark ? const Color(0xFF3A3A3C) : Colors.white);
    final alpha = (lensOpacity * (isDark ? 0.92 : 1.045)).clamp(0.0, 1.0);
    return base.withValues(alpha: alpha);
  }

  Color get indicatorBackgroundBottom {
    final base = lensColor ?? (isDark ? const Color(0xFF242426) : Colors.white);
    final alpha = (lensOpacity * (isDark ? 0.70 : 0.965)).clamp(0.0, 1.0);
    return base.withValues(alpha: alpha);
  }

  Color get indicatorBorderTop => isDark
      ? Colors.white.withValues(alpha: 0.45)
      : Colors.white.withValues(alpha: 0.95);

  Color get indicatorBorderBottom => isDark
      ? Colors.white.withValues(alpha: 0.15)
      : Colors.white.withValues(alpha: 0.35);

  Color get indicatorGlow =>
      accentColor.withValues(alpha: isDark ? 0.30 : 0.18);

  Color get resolvedLensShadowColor =>
      lensShadowColor ??
      (isDark
          ? Colors.black.withValues(alpha: 0.50)
          : const Color(0xFF002244).withValues(alpha: 0.08));

  Color get resolvedActiveIconColor =>
      activeIconColor ??
      (isDark
          ? (accentColor == const Color(0xFF007AFF)
              ? Colors.white
              : accentColor)
          : accentColor);

  Color get resolvedInactiveIconColor =>
      inactiveIconColor ??
      (isDark
          ? const Color(0xFF8E8E93).withValues(alpha: 0.85)
          : const Color(0xFF636366).withValues(alpha: 0.80));

  Color get resolvedActiveLabelColor =>
      activeLabelColor ?? (isDark ? Colors.white : accentColor);

  Color get resolvedInactiveLabelColor =>
      inactiveLabelColor ??
      (isDark
          ? const Color(0xFF8E8E93).withValues(alpha: 0.70)
          : const Color(0xFF8E8E93));

  Color get resolvedBadgeColor => badgeColor ?? const Color(0xFFFF3B30);

  Color get resolvedBadgeTextColor => badgeTextColor ?? Colors.white;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LiquidGlassThemeData &&
        other.themeMode == themeMode &&
        other.brightness == brightness &&
        other.enableBlur == enableBlur &&
        other.blurSigma == blurSigma &&
        other.dockOpacity == dockOpacity &&
        other.lensOpacity == lensOpacity &&
        other.dockBackgroundColor == dockBackgroundColor &&
        other.lensColor == lensColor &&
        other.accentColor == accentColor &&
        other.activeIconColor == activeIconColor &&
        other.inactiveIconColor == inactiveIconColor &&
        other.activeLabelColor == activeLabelColor &&
        other.inactiveLabelColor == inactiveLabelColor &&
        other.labelTextStyle == labelTextStyle &&
        other.activeLabelTextStyle == activeLabelTextStyle &&
        other.badgeColor == badgeColor &&
        other.badgeTextColor == badgeTextColor &&
        other.dockShadowColor == dockShadowColor &&
        other.lensShadowColor == lensShadowColor &&
        other.dockGradient == dockGradient;
  }

  @override
  int get hashCode => Object.hashAll([
        themeMode,
        brightness,
        enableBlur,
        blurSigma,
        dockOpacity,
        lensOpacity,
        dockBackgroundColor,
        lensColor,
        accentColor,
        activeIconColor,
        inactiveIconColor,
        activeLabelColor,
        inactiveLabelColor,
        labelTextStyle,
        activeLabelTextStyle,
        badgeColor,
        badgeTextColor,
        dockShadowColor,
        lensShadowColor,
        dockGradient,
      ]);
}
