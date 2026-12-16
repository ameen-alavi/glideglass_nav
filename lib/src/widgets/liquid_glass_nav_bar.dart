import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../controllers/liquid_glass_controller.dart';
import '../models/liquid_nav_item.dart';
import '../painters/liquid_glass_dock_painter.dart';
import '../painters/liquid_indicator_painter.dart';
import '../theme/liquid_glass_theme.dart';
import '../theme/liquid_spring_config.dart';
import 'glass_tab_item.dart';

/// Floating Apple-inspired Liquid Glass Bottom Navigation Bar.
///
/// Features:
/// - Continuous horizontal drag tracking across tabs.
/// - Dynamic liquid squash & stretch morphing with volume conservation.
/// - Optical glass translucency with real-time background blur.
/// - Specular edge highlights, surface glare, and 3D floating shadows.
/// - Critically damped spring-based settling physics.
/// - Responsive mobile layout adapting to safe areas and desktop/web widths.
/// - Optional external controller for bidirectional page synchronization.
class LiquidGlassNavBar extends StatefulWidget {
  /// Navigation destinations. Must contain at least 2 items.
  final List<LiquidNavItem> items;

  /// Index of the currently selected tab. Must be in range `[0, items.length - 1]`.
  final int currentIndex;

  /// Callback invoked when a tab is tapped or settled upon after a drag gesture.
  final ValueChanged<int> onItemSelected;

  /// Visual theme and glass material styling. If null, adopts adaptive appearance.
  final LiquidGlassThemeData? theme;

  /// Spring physics configuration for the settling animation.
  final LiquidSpringConfig springConfig;

  /// Fluidity and dynamic stretch factor (0.0 = rigid, 1.0 = standard, 2.0 = ultra-fluid).
  final double elasticity;

  /// Whether the user can drag continuously across tabs.
  /// When false, items respond to taps only.
  final bool enableDrag;

  /// Whether to provide haptic feedback during tab snapping and settling.
  final bool enableHaptics;

  /// Whether the liquid glass indicator lens subtly magnifies on touch-and-hold
  /// and continuous drag gestures, inspired by the iOS Dock.
  final bool enableMagnification;

  /// Peak scale multiplier applied to the glass lens when touched and held.
  ///
  /// Defaults to `1.13` (13% subtle magnification). Must be between `1.0` and `1.5`.
  final double magnificationScale;

  /// Height of the floating dock container. Defaults to 68.0.
  final double height;

  /// Maximum constraint width of the dock. Defaults to 410.0.
  final double maxWidth;

  /// Outer margin around the dock. If null, adapts to device bottom insets.
  final EdgeInsetsGeometry? margin;

  /// Optional external controller for advanced synchronization (e.g. PageView).
  /// If omitted, [LiquidGlassNavBar] creates and manages its own controller.
  final LiquidGlassController? controller;

  const LiquidGlassNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onItemSelected,
    this.theme,
    this.springConfig = LiquidSpringConfig.standard,
    this.elasticity = 1.0,
    this.enableDrag = true,
    this.enableHaptics = true,
    this.enableMagnification = true,
    this.magnificationScale = 1.13,
    this.height = 68.0,
    this.maxWidth = 410.0,
    this.margin,
    this.controller,
  })  : assert(
            items.length >= 2, 'LiquidGlassNavBar must have at least 2 items.'),
        assert(
          currentIndex >= 0 && currentIndex < items.length,
          'currentIndex must be between 0 and items.length - 1.',
        ),
        assert(height >= 40.0, 'height must be at least 40.0.'),
        assert(elasticity >= 0.0, 'elasticity must be non-negative.'),
        assert(
          magnificationScale >= 1.0 && magnificationScale <= 1.5,
          'magnificationScale must be between 1.0 and 1.5.',
        );

  @override
  State<LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends State<LiquidGlassNavBar>
    with TickerProviderStateMixin {
  late LiquidGlassController _controller;
  bool _createdOwnController = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  void _initController() {
    if (widget.controller != null) {
      _controller = widget.controller!;
      _createdOwnController = false;
    } else {
      _controller = LiquidGlassController(
        itemCount: widget.items.length,
        vsync: this,
        initialIndex: widget.currentIndex,
        enableHaptics: widget.enableHaptics,
        elasticity: widget.elasticity,
        springConfig: widget.springConfig,
        enableDrag: widget.enableDrag,
      );
      _createdOwnController = true;
    }
  }

  @override
  void didUpdateWidget(covariant LiquidGlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      if (_createdOwnController) {
        _controller.dispose();
      }
      _initController();
    } else {
      _controller.updateConfiguration(
        enableHaptics: widget.enableHaptics,
        elasticity: widget.elasticity,
        springConfig: widget.springConfig,
        enableDrag: widget.enableDrag,
      );

      if (widget.currentIndex != oldWidget.currentIndex &&
          widget.currentIndex != _controller.selectedIndex &&
          _controller.gestureState == LiquidNavGestureState.idle) {
        _controller.animateToTab(widget.currentIndex);
      }
    }
  }

  @override
  void dispose() {
    if (_createdOwnController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveTheme =
        (widget.theme ?? const LiquidGlassThemeData()).resolve(context);
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.padding.bottom;
    final screenWidth = mediaQuery.size.width;

    final dockHeight = widget.height;
    final cornerRadius = dockHeight / 2.0;

    final defaultPadding = EdgeInsets.only(
      bottom: math.max(16.0, bottomInset + 8.0),
      left: 18.0,
      right: 18.0,
    );
    final effectiveMargin = widget.margin ?? defaultPadding;
    final resolvedHorizontalMargin =
        effectiveMargin.resolve(Directionality.of(context)).horizontal;

    return Padding(
      padding: effectiveMargin,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : math.max(0.0, screenWidth - resolvedHorizontalMargin);
          final barWidth =
              math.max(0.0, math.min(availableWidth, widget.maxWidth));

          return Center(
            child: SizedBox(
              width: barWidth,
              height: dockHeight,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return _buildLiquidGlassDock(
                    context: context,
                    width: barWidth,
                    height: dockHeight,
                    cornerRadius: cornerRadius,
                    theme: effectiveTheme,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLiquidGlassDock({
    required BuildContext context,
    required double width,
    required double height,
    required double cornerRadius,
    required LiquidGlassThemeData theme,
  }) {
    final tabWidth = width / widget.items.length;
    final indicatorWidth = math.max(0.0, tabWidth - 10.0);
    final indicatorHeight = math.max(0.0, height - 12.0);
    final indicatorCenterX = tabWidth * (_controller.continuousIndex + 0.5);
    final indicatorCenterY = height / 2.0;
    final tabAlignment =
        0.5 + 0.5 * math.cos(2.0 * math.pi * _controller.continuousIndex);

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) => _controller.handlePointerDown(event, width),
      onPointerMove: (event) => _controller.handlePointerMove(event, width),
      onPointerUp: (event) => _controller.handlePointerUp(
        event: event,
        totalWidth: width,
        onTabSelected: widget.onItemSelected,
      ),
      onPointerCancel: (event) => _controller.handlePointerCancel(event),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. External Depth Shadow & Optical Background Blur
          ClipRRect(
            borderRadius: BorderRadius.circular(cornerRadius),
            child: theme.enableBlur && theme.blurSigma > 0.0
                ? BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: theme.blurSigma,
                      sigmaY: theme.blurSigma,
                    ),
                    child: SizedBox(
                      width: width,
                      height: height,
                    ),
                  )
                : SizedBox(
                    width: width,
                    height: height,
                  ),
          ),

          // 2. Outer Glass Dock Painter (Rim lighting, base tint, surface glare)
          CustomPaint(
            size: Size(width, height),
            painter: LiquidGlassDockPainter(
              theme: theme,
              cornerRadius: cornerRadius,
            ),
          ),

          // 3. Dynamic Liquid Glass Selection Indicator ("The Lens")
          CustomPaint(
            size: Size(width, height),
            painter: LiquidIndicatorPainter(
              centerX: indicatorCenterX,
              centerY: indicatorCenterY,
              width: indicatorWidth,
              height: indicatorHeight,
              stretch: _controller.stretch,
              velocityX: _controller.velocityX,
              pressDepth: _controller.pressDepth,
              theme: theme,
              elasticity: widget.elasticity,
              tabAlignment: tabAlignment,
              enableMagnification: widget.enableMagnification,
              magnificationScale: widget.magnificationScale,
            ),
          ),

          // 4. Interactive Tab Items Row
          SizedBox(
            width: width,
            height: height,
            child: Row(
              children: List.generate(widget.items.length, (index) {
                return GlassTabItem(
                  item: widget.items[index],
                  index: index,
                  continuousIndex: _controller.continuousIndex,
                  theme: theme,
                  onTap: () {
                    _controller.animateToTab(
                      index,
                      onTabSelected: widget.onItemSelected,
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
