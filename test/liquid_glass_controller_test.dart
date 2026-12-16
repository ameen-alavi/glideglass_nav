import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glideglass_nav/glideglass_nav.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LiquidGlassController Unit Tests', () {
    test('initializes with correct default values', () {
      final vsync = const TestVSync();
      final controller = LiquidGlassController(
        itemCount: 4,
        vsync: vsync,
        initialIndex: 0,
      );

      expect(controller.selectedIndex, equals(0));
      expect(controller.continuousIndex, equals(0.0));
      expect(controller.stretch, equals(1.0));
      expect(controller.velocityX, equals(0.0));
      expect(controller.isDragging, isFalse);
      expect(controller.gestureState, equals(LiquidNavGestureState.idle));

      controller.dispose();
    });

    test('pointer down and move updates continuous index and velocity', () {
      final vsync = const TestVSync();
      final controller = LiquidGlassController(
        itemCount: 4,
        vsync: vsync,
        initialIndex: 0,
      );

      const totalWidth = 400.0; // 100px per tab

      // Touch down at slot 0 (x = 50)
      controller.handlePointerDown(
        const PointerDownEvent(position: Offset(50, 30)),
        totalWidth,
      );

      expect(controller.gestureState, equals(LiquidNavGestureState.pressed));

      // Drag to slot 1 (x = 150)
      controller.handlePointerMove(
        const PointerMoveEvent(position: Offset(150, 30)),
        totalWidth,
      );

      expect(controller.isDragging, isTrue);
      // Continuous index: (150 / 100) - 0.5 = 1.0 (centered on tab 1)
      expect(controller.continuousIndex, closeTo(1.0, 0.05));

      // Drag to slot 2 (x = 250)
      controller.handlePointerMove(
        const PointerMoveEvent(position: Offset(250, 30)),
        totalWidth,
      );

      expect(controller.continuousIndex, closeTo(2.0, 0.05));

      // Release pointer at slot 2
      int? selectedTab;
      controller.handlePointerUp(
        event: const PointerUpEvent(position: Offset(250, 30)),
        totalWidth: totalWidth,
        onTabSelected: (tab) {
          selectedTab = tab;
        },
      );

      expect(selectedTab, equals(2));
      expect(controller.selectedIndex, equals(2));

      controller.dispose();
    });

    test('rubber band damping prevents unbounded overflow', () {
      final vsync = const TestVSync();
      final controller = LiquidGlassController(
        itemCount: 4,
        vsync: vsync,
        initialIndex: 0,
      );

      const totalWidth = 400.0;

      controller.handlePointerDown(
        const PointerDownEvent(position: Offset(50, 30)),
        totalWidth,
      );

      // Drag way to the left (negative coordinates)
      controller.handlePointerMove(
        const PointerMoveEvent(position: Offset(-200, 30)),
        totalWidth,
      );

      // Rubber banding should clamp and resist
      expect(controller.continuousIndex, lessThan(0.0));
      expect(controller.continuousIndex, greaterThan(-1.5));

      // Drag way to the right beyond tab 3 (x > 400)
      controller.handlePointerMove(
        const PointerMoveEvent(position: Offset(650, 30)),
        totalWidth,
      );

      // Continuous index should resist beyond 3.0
      expect(controller.continuousIndex, greaterThan(3.0));
      expect(controller.continuousIndex, lessThan(4.5));

      controller.dispose();
    });

    test('direct tap settles immediately on tapped index', () {
      final vsync = const TestVSync();
      final controller = LiquidGlassController(
        itemCount: 4,
        vsync: vsync,
        initialIndex: 0,
      );

      const totalWidth = 400.0; // tabs at 0..100, 100..200, 200..300, 300..400

      // Tap on Favorites (slot 2: x = 250) without moving
      controller.handlePointerDown(
        const PointerDownEvent(position: Offset(250, 30)),
        totalWidth,
      );

      int? selectedTab;
      controller.handlePointerUp(
        event: const PointerUpEvent(position: Offset(250, 30)),
        totalWidth: totalWidth,
        onTabSelected: (tab) {
          selectedTab = tab;
        },
      );

      expect(selectedTab, equals(2));
      expect(controller.selectedIndex, equals(2));

      controller.dispose();
    });

    test('animateToTab triggers smooth spring transition', () {
      final vsync = const TestVSync();
      final controller = LiquidGlassController(
        itemCount: 4,
        vsync: vsync,
        initialIndex: 0,
      );

      int? selectedTab;
      controller.animateToTab(3, onTabSelected: (tab) {
        selectedTab = tab;
      });

      expect(selectedTab, equals(3));
      expect(controller.selectedIndex, equals(3));

      controller.dispose();
    });
  });
}
