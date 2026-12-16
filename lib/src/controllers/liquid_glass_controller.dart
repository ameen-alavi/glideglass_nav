import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import '../theme/liquid_spring_config.dart';

/// Interaction gesture state of the Liquid Glass navigation bar.
enum LiquidNavGestureState {
  /// At rest on a selected tab.
  idle,

  /// User has placed a pointer down without significant movement.
  pressed,

  /// User is actively dragging horizontally across tabs.
  dragging,

  /// Pointer was released; currently settling onto the target tab via spring physics.
  settling,
}

/// Controller managing continuous pointer tracking, spring settling simulation,
/// dynamic velocity calculations, and liquid morphing factors.
class LiquidGlassController extends ChangeNotifier {
  final int itemCount;
  final TickerProvider vsync;
  bool enableHaptics;
  double elasticity;
  LiquidSpringConfig springConfig;
  bool enableDrag;

  int _selectedIndex;
  double _continuousIndex;
  double _velocityX = 0.0;
  double _stretch = 1.0;
  double _pressDepth = 0.0;
  LiquidNavGestureState _gestureState = LiquidNavGestureState.idle;

  // Gesture tracking state
  int? _activePointer;
  Offset? _pointerDownPosition;
  Duration? _lastMoveTimeStamp;
  double _lastMoveX = 0.0;
  int _lastNearestIndex = 0;
  bool _hasMovedPastSlop = false;

  late final AnimationController _springAnimController;
  late final AnimationController _pressAnimController;

  LiquidGlassController({
    required this.itemCount,
    required this.vsync,
    int initialIndex = 0,
    this.enableHaptics = true,
    this.elasticity = 1.0,
    this.springConfig = LiquidSpringConfig.standard,
    this.enableDrag = true,
  })  : assert(itemCount >= 2, 'itemCount must be at least 2.'),
        assert(
          initialIndex >= 0 && initialIndex < itemCount,
          'initialIndex must be between 0 and itemCount - 1.',
        ),
        _selectedIndex = initialIndex,
        _continuousIndex = initialIndex.toDouble(),
        _lastNearestIndex = initialIndex {
    _springAnimController = AnimationController(
      vsync: vsync,
      lowerBound: double.negativeInfinity,
      upperBound: double.infinity,
    )..addListener(_onSpringAnimationTick);

    _pressAnimController = AnimationController(
      vsync: vsync,
      lowerBound: -0.2,
      upperBound: 1.5,
      value: 0.0,
    )..addListener(() {
        _pressDepth = _pressAnimController.value.clamp(0.0, 1.25);
        notifyListeners();
      });
  }

  // Getters
  int get selectedIndex => _selectedIndex;
  double get continuousIndex => _continuousIndex;
  double get velocityX => _velocityX;
  double get stretch => _stretch;
  double get pressDepth => _pressDepth;
  LiquidNavGestureState get gestureState => _gestureState;
  bool get isDragging => _gestureState == LiquidNavGestureState.dragging;

  /// Dynamically updates runtime parameters without recreating the controller.
  void updateConfiguration({
    bool? enableHaptics,
    double? elasticity,
    LiquidSpringConfig? springConfig,
    bool? enableDrag,
  }) {
    if (enableHaptics != null) this.enableHaptics = enableHaptics;
    if (elasticity != null) this.elasticity = elasticity;
    if (springConfig != null) this.springConfig = springConfig;
    if (enableDrag != null) this.enableDrag = enableDrag;
  }

  void _onSpringAnimationTick() {
    _continuousIndex = _springAnimController.value;

    // Decay stretch and velocity towards resting state during spring settle
    final springVelocity = _springAnimController.velocity;
    _velocityX = (springVelocity / 6.0).clamp(-1.0, 1.0);
    _stretch = 1.0 + (_velocityX.abs() * 0.28 * elasticity);

    _checkHapticFeedback();
    notifyListeners();
  }

  void _checkHapticFeedback() {
    if (!enableHaptics) return;
    final nearest = _continuousIndex.round().clamp(0, itemCount - 1);
    if (nearest != _lastNearestIndex) {
      _lastNearestIndex = nearest;
      _safeSelectionClick();
    }
  }

  void _safeSelectionClick() {
    if (!enableHaptics) return;
    try {
      HapticFeedback.selectionClick().catchError((_) {});
    } catch (_) {
      // Safe no-op on platforms without haptic support
    }
  }

  void _safeLightImpact() {
    if (!enableHaptics) return;
    try {
      HapticFeedback.lightImpact().catchError((_) {});
    } catch (_) {
      // Safe no-op
    }
  }

  void _animatePressTo(double target) {
    final currentVelocity =
        _pressAnimController.isAnimating ? _pressAnimController.velocity : 0.0;
    final clampedElasticity = elasticity.clamp(0.4, 1.8);
    final spring = target > 0.5
        ? SpringDescription(
            mass: 1.0,
            stiffness: 360.0 * (0.85 + 0.15 * clampedElasticity),
            damping: 25.0,
          )
        : const SpringDescription(
            mass: 1.0,
            stiffness: 300.0,
            damping: 31.0,
          );

    _pressAnimController.animateWith(
      SpringSimulation(spring, _pressDepth, target, currentVelocity),
    );
  }

  /// Called when pointer touches down on the navigation bar.
  void handlePointerDown(PointerDownEvent event, double totalWidth) {
    if (_activePointer != null) return;
    if (_springAnimController.isAnimating) {
      _springAnimController.stop();
    }

    _activePointer = event.pointer;
    _pointerDownPosition = event.localPosition;
    _lastMoveTimeStamp = event.timeStamp;
    _lastMoveX = event.localPosition.dx;
    _hasMovedPastSlop = false;
    _gestureState = LiquidNavGestureState.pressed;

    _animatePressTo(1.0);
    notifyListeners();
  }

  /// Called as pointer moves across navigation tabs.
  void handlePointerMove(PointerMoveEvent event, double totalWidth) {
    if (_pointerDownPosition == null || _activePointer != event.pointer) return;

    final currentX = event.localPosition.dx;
    final deltaFromDown = (currentX - _pointerDownPosition!.dx).abs();

    if (!_hasMovedPastSlop && deltaFromDown > 4.0) {
      _hasMovedPastSlop = true;
      if (enableDrag) {
        _gestureState = LiquidNavGestureState.dragging;
      }
    }

    if (!enableDrag) return;

    final dtMs = (event.timeStamp - (_lastMoveTimeStamp ?? event.timeStamp))
            .inMicroseconds /
        1000.0; // ms
    final dx = currentX - _lastMoveX;
    final tabWidth = totalWidth / itemCount;

    // Velocity normalized by tabWidth (tabs/ms) for consistent behavior
    // across all screen widths and tab counts.
    double tabVelocity = 0.0;
    if (dtMs > 0.5 && tabWidth > 0.0) {
      tabVelocity = (dx / tabWidth) / dtMs;
    }

    _lastMoveTimeStamp = event.timeStamp;
    _lastMoveX = currentX;

    // Map pointer X directly to continuous tab index
    final rawIndex = (currentX / tabWidth) - 0.5;

    // Apply smooth rubber-band resistance when dragged past boundaries
    _continuousIndex = _applyRubberBandDamping(rawIndex);

    // Dynamic liquid stretch & normalized velocity (calibrated to ~88-90px base tab width)
    _velocityX = (tabVelocity * 36.0).clamp(-1.0, 1.0);
    final tabSpeed = tabVelocity.abs();
    _stretch = 1.0 + ((tabSpeed * 16.0).clamp(0.0, 0.42) * elasticity);

    _checkHapticFeedback();
    notifyListeners();
  }

  /// Called when pointer is released from the bar.
  void handlePointerUp({
    required PointerUpEvent event,
    required double totalWidth,
    required ValueChanged<int> onTabSelected,
  }) {
    if (_activePointer != event.pointer) return;
    _activePointer = null;
    _pointerDownPosition = null;
    _animatePressTo(0.0);

    // Clear stale fling momentum if pointer was held stationary before release
    final pauseMs = (event.timeStamp - (_lastMoveTimeStamp ?? event.timeStamp))
        .inMilliseconds;
    if (pauseMs > 80) {
      _velocityX = 0.0;
    }

    final tabWidth = totalWidth / itemCount;
    int targetIndex;

    if (!_hasMovedPastSlop) {
      // Direct tap on a tab slot
      final tappedIndex =
          (event.localPosition.dx / tabWidth).floor().clamp(0, itemCount - 1);
      targetIndex = tappedIndex;
    } else if (enableDrag) {
      // Continuous drag release: evaluate current position and inertial momentum
      final projected = _continuousIndex + (_velocityX * 0.35);
      targetIndex = projected.round().clamp(0, itemCount - 1);
    } else {
      // Moved past slop but drag is disabled: restore current selected tab
      targetIndex = _selectedIndex;
    }

    _settleTo(targetIndex, onTabSelected: onTabSelected);
  }

  /// Called if gesture was cancelled by system.
  void handlePointerCancel([PointerCancelEvent? event]) {
    if (event != null && _activePointer != event.pointer) return;
    _activePointer = null;
    _pointerDownPosition = null;
    _animatePressTo(0.0);
    _settleTo(_selectedIndex);
  }

  /// Programmatic animated transition to a specific tab.
  void animateToTab(int targetIndex, {ValueChanged<int>? onTabSelected}) {
    if (targetIndex < 0 || targetIndex >= itemCount) return;
    _settleTo(targetIndex, onTabSelected: onTabSelected);
  }

  /// Synchronize continuous index externally (e.g. while swiping a PageView).
  void setContinuousIndexFromPage(double page) {
    if (_gestureState != LiquidNavGestureState.idle) return;
    _continuousIndex = page.clamp(0.0, (itemCount - 1).toDouble());
    _selectedIndex = page.round().clamp(0, itemCount - 1);
    _checkHapticFeedback();
    notifyListeners();
  }

  void _settleTo(int targetIndex, {ValueChanged<int>? onTabSelected}) {
    _gestureState = LiquidNavGestureState.settling;
    _selectedIndex = targetIndex;
    _lastNearestIndex = targetIndex;

    _safeLightImpact();

    final spring = SpringDescription(
      mass: springConfig.mass,
      stiffness: springConfig.stiffness * (1.0 + (elasticity - 1.0) * 0.3),
      damping: springConfig.damping,
    );

    final simulation = SpringSimulation(
      spring,
      _continuousIndex,
      targetIndex.toDouble(),
      _velocityX * 2.0,
    );

    _springAnimController.animateWith(simulation).then((_) {
      if (_gestureState != LiquidNavGestureState.settling) return;
      _gestureState = LiquidNavGestureState.idle;
      _stretch = 1.0;
      _velocityX = 0.0;
      _continuousIndex = targetIndex.toDouble();
      notifyListeners();
    });

    if (onTabSelected != null) {
      onTabSelected(targetIndex);
    }
  }

  /// Rubber band damping formula for overdrag beyond tab bounds.
  double _applyRubberBandDamping(double raw) {
    if (raw < 0.0) {
      final overdrag = -raw;
      final damped = (overdrag / (1.0 + overdrag * 0.6)) * 0.45;
      return -damped;
    } else if (raw > (itemCount - 1).toDouble()) {
      final overdrag = raw - (itemCount - 1).toDouble();
      final damped = (overdrag / (1.0 + overdrag * 0.6)) * 0.45;
      return (itemCount - 1).toDouble() + damped;
    }
    return raw;
  }

  @override
  void dispose() {
    _springAnimController.dispose();
    _pressAnimController.dispose();
    super.dispose();
  }
}
