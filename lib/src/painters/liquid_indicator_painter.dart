import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/liquid_glass_theme.dart';

/// CustomPainter that renders the interactive Liquid Glass Selection Indicator ("The Lens").
///
/// Features:
/// - Real-time continuous positioning tracking pointer.
/// - Dynamic liquid squash & stretch morphing based on drag velocity.
/// - Convex optical glass lens reflection.
/// - Organic rounded droplet geometry.
/// - Accent-colored inner refraction bloom.
/// - Floating contact shadow cast onto the dock surface.
class LiquidIndicatorPainter extends CustomPainter {
  final double centerX;
  final double centerY;
  final double width;
  final double height;
  final double
      stretch; // Continuous stretch multiplier (1.0 = resting, >1.0 = elongated)
  final double velocityX; // Normalized velocity (-1.0 to 1.0)
  final double pressDepth; // 0.0 (rest) to 1.0 (fully pressed/dragged)
  final LiquidGlassThemeData theme;
  final double elasticity;
  final double
      tabAlignment; // 1.0 when centered on a tab, 0.0 midway between tabs
  final bool enableMagnification;
  final double magnificationScale;

  LiquidIndicatorPainter({
    required this.centerX,
    required this.centerY,
    required this.width,
    required this.height,
    required this.stretch,
    required this.velocityX,
    required this.pressDepth,
    required this.theme,
    this.elasticity = 1.0,
    this.tabAlignment = 1.0,
    this.enableMagnification = true,
    this.magnificationScale = 1.13,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate dynamic dimensions with volume conservation and touch magnification
    final effectiveStretch = math.max(0.85, math.min(1.45, stretch));

    double magnification = 1.0;
    if (enableMagnification && pressDepth > 0.0 && magnificationScale > 1.0) {
      final elasticityScale = 0.75 + 0.25 * elasticity.clamp(0.0, 1.6);
      final positionFactor = 0.72 + 0.28 * tabAlignment.clamp(0.0, 1.0);
      magnification = 1.0 +
          ((magnificationScale - 1.0) *
              pressDepth *
              positionFactor *
              elasticityScale);
    }

    final currentWidth = width * magnification * effectiveStretch;
    final currentHeight =
        (height * magnification) / math.sqrt(effectiveStretch);
    final cornerRadius = currentHeight / 2.0;

    // Center offset including velocity-based organic tilt/droplet shift
    final dropletShift = velocityX * 4.0 * elasticity;
    final indicatorRect = Rect.fromCenter(
      center: Offset(centerX + dropletShift, centerY),
      width: currentWidth,
      height: currentHeight,
    );

    final rrect =
        RRect.fromRectAndRadius(indicatorRect, Radius.circular(cornerRadius));

    // 1. Draw contact shadow on dock floor
    _drawContactShadow(canvas, rrect);

    // 2. Draw accent refraction bloom
    _drawAccentGlow(canvas, indicatorRect);

    // 3. Draw liquid glass lens base
    _drawLensBase(canvas, indicatorRect, rrect);

    // 4. Draw precision glass lens perimeter rim
    _drawLensRim(canvas, indicatorRect, rrect);

    // 5. Draw leading-edge velocity reflection streak when moving fast
    if (velocityX.abs() > 0.15) {
      _drawVelocityStreak(canvas, indicatorRect, rrect);
    }
  }

  void _drawContactShadow(Canvas canvas, RRect rrect) {
    final shadowColor = theme.resolvedLensShadowColor;
    final shadowPaint = Paint()
      ..color = shadowColor.withValues(
        alpha: shadowColor.a * (1.0 + pressDepth * 0.4),
      )
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        6.0 + pressDepth * 3.0,
      );

    final shadowRRect = rrect.shift(Offset(0, 2.5 + pressDepth * 1.5));
    canvas.drawRRect(shadowRRect, shadowPaint);
  }

  void _drawAccentGlow(Canvas canvas, Rect rect) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.85,
        colors: [
          theme.indicatorGlow.withValues(
            alpha: theme.indicatorGlow.a * (0.9 + pressDepth * 0.3),
          ),
          theme.indicatorGlow.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect.inflate(8.0));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.inflate(4.0),
        Radius.circular(rect.height / 2),
      ),
      glowPaint,
    );
  }

  void _drawLensBase(Canvas canvas, Rect rect, RRect rrect) {
    // Translucent glossy glass body with specular top glare
    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          theme.indicatorBackgroundTop,
          theme.indicatorBackgroundBottom,
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, basePaint);

    // Internal specular highlight (convex lens optical reflection)
    canvas.save();
    canvas.clipRRect(rrect);

    final highlightRect = Rect.fromCenter(
      center: Offset(rect.center.dx, rect.top + rect.height * 0.22),
      width: rect.width * 0.75,
      height: rect.height * 0.45,
    );

    final highlightPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.topCenter,
        radius: 0.8,
        colors: [
          theme.isDark
              ? Colors.white.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(highlightRect);

    canvas.drawOval(highlightRect, highlightPaint);
    canvas.restore();
  }

  void _drawLensRim(Canvas canvas, Rect rect, RRect rrect) {
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          theme.indicatorBorderTop,
          theme.indicatorBorderBottom,
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);
  }

  void _drawVelocityStreak(Canvas canvas, Rect rect, RRect rrect) {
    canvas.save();
    canvas.clipRRect(rrect);

    final isMovingRight = velocityX > 0;
    final streakCenter = Offset(
      isMovingRight ? rect.right - 8.0 : rect.left + 8.0,
      rect.center.dy,
    );

    final streakRect = Rect.fromCenter(
      center: streakCenter,
      width: 14.0,
      height: rect.height * 0.7,
    );

    final streakPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.35 * velocityX.abs()),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 1.0],
      ).createShader(streakRect);

    canvas.drawOval(streakRect, streakPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LiquidIndicatorPainter oldDelegate) {
    return centerX != oldDelegate.centerX ||
        centerY != oldDelegate.centerY ||
        width != oldDelegate.width ||
        height != oldDelegate.height ||
        stretch != oldDelegate.stretch ||
        velocityX != oldDelegate.velocityX ||
        pressDepth != oldDelegate.pressDepth ||
        elasticity != oldDelegate.elasticity ||
        tabAlignment != oldDelegate.tabAlignment ||
        enableMagnification != oldDelegate.enableMagnification ||
        magnificationScale != oldDelegate.magnificationScale ||
        theme != oldDelegate.theme;
  }
}
