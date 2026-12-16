import 'package:flutter/material.dart';
import '../theme/liquid_glass_theme.dart';

/// CustomPainter rendering the outer Liquid Glass dock container.
///
/// Features:
/// - Curved optical glass rim lighting.
/// - Multi-tier floating depth shadows.
/// - Top-edge specular highlights simulating overhead refraction.
/// - Ambient light reflection across the glass surface.
class LiquidGlassDockPainter extends CustomPainter {
  final LiquidGlassThemeData theme;
  final double cornerRadius;

  LiquidGlassDockPainter({
    required this.theme,
    required this.cornerRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(cornerRadius));

    // 1. Draw multi-stage floating drop shadows to elevate dock from background
    _drawElevatedShadows(canvas, rrect);

    // 2. Base Translucent Glass Tint with prismatic sheen
    final fillPaint = Paint()
      ..shader = (theme.dockGradient ??
              LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.dockBackgroundTop,
                  theme.dockBackgroundBottom,
                ],
                stops: const [0.0, 1.0],
              ))
          .createShader(rect);

    canvas.drawRRect(rrect, fillPaint);

    // 3. Convex Surface Reflection (curved specular glare on the upper half)
    _drawSurfaceSpecularGlare(canvas, size, rrect);

    // 4. Perimeter Glass Rim (sharp optical chamfer)
    _drawGlassRim(canvas, rect, rrect);

    // 5. Secondary Inner Refraction Bevel
    _drawInnerBevel(canvas, rect, rrect);
  }

  void _drawElevatedShadows(Canvas canvas, RRect rrect) {
    final shadowColor = theme.resolvedDockShadowColor;

    // Deep diffuse ambient shadow
    final ambientShadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26.0);

    final ambientRRect = rrect.shift(const Offset(0, 10));
    canvas.drawRRect(ambientRRect, ambientShadowPaint);

    // Crisp contact shadow directly beneath dock
    final contactShadowPaint = Paint()
      ..color = shadowColor.withValues(alpha: shadowColor.a * 0.75)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

    final contactRRect = rrect.shift(const Offset(0, 3));
    canvas.drawRRect(contactRRect, contactShadowPaint);
  }

  void _drawSurfaceSpecularGlare(Canvas canvas, Size size, RRect clipRRect) {
    canvas.save();
    canvas.clipRRect(clipRRect);

    final glareRect = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.15),
      width: size.width * 0.90,
      height: size.height * 0.75,
    );

    final glarePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.topCenter,
        radius: 0.9,
        colors: [
          theme.isDark
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(glareRect);

    canvas.drawOval(glareRect, glarePaint);
    canvas.restore();
  }

  void _drawGlassRim(Canvas canvas, Rect rect, RRect rrect) {
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          theme.dockBorderTop,
          theme.dockBorderBottom,
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);
  }

  void _drawInnerBevel(Canvas canvas, Rect rect, RRect rrect) {
    final insetRRect = rrect.deflate(1.2);
    final bevelPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          theme.dockInnerBevel,
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45],
      ).createShader(rect);

    canvas.drawRRect(insetRRect, bevelPaint);
  }

  @override
  bool shouldRepaint(covariant LiquidGlassDockPainter oldDelegate) {
    return theme != oldDelegate.theme ||
        cornerRadius != oldDelegate.cornerRadius;
  }
}
