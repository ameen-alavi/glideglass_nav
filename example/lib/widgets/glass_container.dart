import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/glass_theme.dart';

/// Reusable Apple-inspired Liquid Glass container with real-time blur,
/// specular edge highlights, translucent gradient, and multi-tier depth shadows.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double? blurSigma;
  final double? opacity;
  final Color? tintColor;
  final Border? customBorder;
  final List<BoxShadow>? customShadows;
  final VoidCallback? onTap;

  const GlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius = 24.0,
    this.blurSigma,
    this.opacity,
    this.tintColor,
    this.customBorder,
    this.customShadows,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final glassTheme = GlassTheme.of(context);
    final isDark = glassTheme.isDark;
    final blur = blurSigma ?? glassTheme.blurSigma;
    final op = opacity ?? (isDark ? 0.50 : 0.65);

    final defaultShadows = customShadows ??
        [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.35)
                : const Color(0xFF0F1E36).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
            spreadRadius: -4,
          ),
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.20)
                : const Color(0xFF0F1E36).withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
            spreadRadius: 0,
          ),
        ];

    Widget content = Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: defaultShadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: CustomPaint(
            painter: _GlassBorderPainter(
              borderRadius: borderRadius,
              isDark: isDark,
              tintColor: tintColor,
              opacity: op,
            ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    tintColor != null
                        ? tintColor!.withValues(alpha: isDark ? op * 0.7 : op * 0.8)
                        : (isDark
                            ? const Color(0xFF2C2C2E).withValues(alpha: op * 0.9)
                            : Colors.white.withValues(alpha: op * 1.1)),
                    tintColor != null
                        ? tintColor!.withValues(alpha: isDark ? op * 0.4 : op * 0.5)
                        : (isDark
                            ? const Color(0xFF18181A).withValues(alpha: op * 0.7)
                            : Colors.white.withValues(alpha: op * 0.6)),
                  ],
                  stops: const [0.0, 1.0],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    return content;
  }
}

class _GlassBorderPainter extends CustomPainter {
  final double borderRadius;
  final bool isDark;
  final Color? tintColor;
  final double opacity;

  _GlassBorderPainter({
    required this.borderRadius,
    required this.isDark,
    this.tintColor,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // Top rim highlight - specular reflection of light hitting the glass edge
    final topHighlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          isDark
              ? Colors.white.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.90),
          isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.20),
          isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.40),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, topHighlightPaint);

    // Inner subtle glow/bevel
    if (borderRadius > 16) {
      final innerRRect = rrect.deflate(1.2);
      final innerBevelPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            isDark
                ? Colors.white.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.50),
            Colors.transparent,
          ],
        ).createShader(rect);

      canvas.drawRRect(innerRRect, innerBevelPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlassBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.isDark != isDark ||
        oldDelegate.tintColor != tintColor ||
        oldDelegate.opacity != opacity;
  }
}
