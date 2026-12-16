import 'package:flutter/widgets.dart';

/// Defines an individual navigation destination for [LiquidGlassNavBar].
///
/// Each item can be rendered using standard [IconData] or custom Flutter [Widget]s
/// (such as SVGs, animated assets, or custom drawing), and supports notification badges,
/// tooltips, and accessibility labels.
class LiquidNavItem {
  /// Standard icon displayed when inactive.
  final IconData? icon;

  /// Optional active icon variant (e.g. filled). If omitted, [icon] is used.
  final IconData? activeIcon;

  /// Optional custom widget (e.g. SVG, Image asset, animated icon).
  /// If provided, this takes precedence over [icon].
  final Widget? customWidget;

  /// Optional active variant for [customWidget].
  final Widget? activeCustomWidget;

  /// Text label displayed beneath the icon.
  final String label;

  /// Numeric badge count (e.g., 3).
  final int? badgeCount;

  /// Custom badge text (e.g., "NEW", "99+"). Takes precedence over [badgeCount].
  final String? badgeText;

  /// Background color of the notification badge.
  final Color? badgeColor;

  /// Text color of the notification badge.
  final Color? badgeTextColor;

  /// Accessibility tooltip and semantics label. If omitted, [label] is used.
  final String? tooltip;

  /// Optional unique widget key.
  final Key? key;

  const LiquidNavItem({
    this.icon,
    this.activeIcon,
    this.customWidget,
    this.activeCustomWidget,
    required this.label,
    this.badgeCount,
    this.badgeText,
    this.badgeColor,
    this.badgeTextColor,
    this.tooltip,
    this.key,
  }) : assert(
          icon != null || customWidget != null,
          'Either icon or customWidget must be provided for LiquidNavItem.',
        );

  /// Builds the visual icon or custom widget for this destination.
  Widget buildIcon(
    BuildContext context, {
    required bool isActive,
    required Color color,
    required double size,
  }) {
    if (customWidget != null) {
      return (isActive && activeCustomWidget != null)
          ? activeCustomWidget!
          : customWidget!;
    }
    final iconData = (isActive && activeIcon != null) ? activeIcon! : icon!;
    return Icon(
      iconData,
      key: key,
      color: color,
      size: size,
    );
  }
}
