import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/liquid_nav_item.dart';
import '../theme/liquid_glass_theme.dart';

/// Individual navigation tab item for [LiquidGlassNavBar].
///
/// Dynamically responds to continuous indicator proximity:
/// - Smooth icon scaling (1.0 -> 1.16).
/// - 3D floating lift (-3.5px Y translation).
/// - Color interpolation between active and inactive states.
/// - Apple-style notification badge with custom text/count support.
/// - Tooltip and semantics accessibility.
/// - Desktop and Web cursor feedback.
class GlassTabItem extends StatelessWidget {
  final LiquidNavItem item;
  final int index;
  final double continuousIndex;
  final LiquidGlassThemeData theme;
  final VoidCallback? onTap;

  const GlassTabItem({
    super.key,
    required this.item,
    required this.index,
    required this.continuousIndex,
    required this.theme,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Proximity to active lens: 1.0 when indicator is centered on this tab, 0.0 when 1+ tabs away
    final distance = (continuousIndex - index).abs();
    final rawProximity = (1.0 - distance).clamp(0.0, 1.0);
    // Smooth cosine curve for natural Apple-like falloff
    final proximity = 0.5 - 0.5 * math.cos(rawProximity * math.pi);

    final iconScale = 1.0 + (0.16 * proximity);
    final iconLift = -3.5 * proximity;

    final iconColor = Color.lerp(
      theme.resolvedInactiveIconColor,
      theme.resolvedActiveIconColor,
      proximity,
    )!;

    final labelColor = Color.lerp(
      theme.resolvedInactiveLabelColor,
      theme.resolvedActiveLabelColor,
      proximity,
    )!;

    final effectiveBadgeColor = item.badgeColor ?? theme.resolvedBadgeColor;
    final effectiveBadgeTextColor =
        item.badgeTextColor ?? theme.resolvedBadgeTextColor;

    final hasBadge = (item.badgeText != null && item.badgeText!.isNotEmpty) ||
        (item.badgeCount != null && item.badgeCount! > 0);

    final baseTextStyle = theme.labelTextStyle ??
        const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.2,
        );

    final activeTextStyle = theme.activeLabelTextStyle ??
        baseTextStyle.copyWith(
          fontWeight: FontWeight.w600,
        );

    final resolvedTextStyle = TextStyle.lerp(
      baseTextStyle.copyWith(color: labelColor),
      activeTextStyle.copyWith(color: labelColor),
      proximity,
    )!;

    final labelTooltip = item.tooltip ?? item.label;

    return Expanded(
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              onTap?.call();
              return null;
            },
          ),
        },
        child: Semantics(
          container: true,
          label: labelTooltip,
          selected: proximity > 0.5,
          button: true,
          onTap: onTap,
          child: Tooltip(
            message: labelTooltip,
            waitDuration: const Duration(milliseconds: 600),
            child: ExcludeSemantics(
              child: Container(
                color: Colors.transparent, // Ensures full touch target
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Dynamic Scaled & Elevated Icon with Badge
                    Transform.translate(
                      offset: Offset(0, iconLift),
                      child: Transform.scale(
                        scale: iconScale,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            item.buildIcon(
                              context,
                              isActive: proximity > 0.5,
                              color: iconColor,
                              size: 24.0,
                            ),

                            // Notification Badge
                            if (hasBadge)
                              Positioned(
                                top: -4.0,
                                right: -10.0,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        item.badgeText != null ? 5.0 : 4.0,
                                    vertical: 1.5,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 16.0,
                                    minHeight: 16.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: effectiveBadgeColor,
                                    borderRadius: BorderRadius.circular(10.0),
                                    boxShadow: [
                                      BoxShadow(
                                        color: effectiveBadgeColor.withValues(
                                            alpha: 0.35),
                                        blurRadius: 4.0,
                                        offset: const Offset(0, 1.5),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      item.badgeText ?? '${item.badgeCount}',
                                      style: TextStyle(
                                        color: effectiveBadgeTextColor,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 3.5),

                    // Label with Proximity Color
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: resolvedTextStyle,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
