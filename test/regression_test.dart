import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glideglass_nav/glideglass_nav.dart';
import 'package:glideglass_nav/src/painters/liquid_indicator_painter.dart';

void main() {
  group('Callback & State Synchronization Regressions', () {
    testWidgets('one touch tap invokes onItemSelected exactly once',
        (WidgetTester tester) async {
      final List<int> selectedIndices = [];
      int currentIndex = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                bottomNavigationBar: LiquidGlassNavBar(
                  currentIndex: currentIndex,
                  onItemSelected: (index) {
                    selectedIndices.add(index);
                    setState(() => currentIndex = index);
                  },
                  items: const [
                    LiquidNavItem(icon: Icons.home, label: 'Home'),
                    LiquidNavItem(icon: Icons.search, label: 'Search'),
                    LiquidNavItem(icon: Icons.favorite, label: 'Favorites'),
                    LiquidNavItem(icon: Icons.person, label: 'Profile'),
                  ],
                ),
              ),
            );
          },
        ),
      );

      await tester.tap(find.text('Search'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(selectedIndices, equals([1]));
      expect(currentIndex, equals(1));

      await tester.tap(find.text('Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(selectedIndices, equals([1, 3]));
      expect(currentIndex, equals(3));
    });

    testWidgets('mouse click invokes onItemSelected exactly once',
        (WidgetTester tester) async {
      final List<int> selectedIndices = [];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              onItemSelected: selectedIndices.add,
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.search, label: 'Search'),
                LiquidNavItem(icon: Icons.person, label: 'Profile'),
              ],
            ),
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      final target = tester.getCenter(find.text('Profile'));
      await gesture.moveTo(target);
      await tester.pump();
      await gesture.down(target);
      await tester.pump();
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 300));

      expect(selectedIndices, equals([2]));
    });

    testWidgets(
        'accessibility semantics tap and keyboard activation invoke onItemSelected once',
        (WidgetTester tester) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        final List<int> selectedIndices = [];
        int currentIndex = 0;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return MaterialApp(
                home: Scaffold(
                  bottomNavigationBar: LiquidGlassNavBar(
                    currentIndex: currentIndex,
                    onItemSelected: (index) {
                      selectedIndices.add(index);
                      setState(() => currentIndex = index);
                    },
                    items: const [
                      LiquidNavItem(icon: Icons.home, label: 'Home'),
                      LiquidNavItem(icon: Icons.search, label: 'Search'),
                      LiquidNavItem(icon: Icons.person, label: 'Profile'),
                    ],
                  ),
                ),
              );
            },
          ),
        );

        // Activate via SemanticsAction.tap
        tester.semantics.tap(find.semantics.byLabel('Search'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(selectedIndices, equals([1]));

        // Activate Profile via Keyboard Focus + Enter
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(selectedIndices.length, equals(2));
        expect(selectedIndices.last, equals(2));
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets('drag release invokes onItemSelected exactly once',
        (WidgetTester tester) async {
      final List<int> selectedIndices = [];
      int currentIndex = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                bottomNavigationBar: LiquidGlassNavBar(
                  currentIndex: currentIndex,
                  onItemSelected: (index) {
                    selectedIndices.add(index);
                    setState(() => currentIndex = index);
                  },
                  items: const [
                    LiquidNavItem(icon: Icons.home, label: 'Home'),
                    LiquidNavItem(icon: Icons.search, label: 'Search'),
                    LiquidNavItem(icon: Icons.favorite, label: 'Favorites'),
                    LiquidNavItem(icon: Icons.person, label: 'Profile'),
                  ],
                ),
              ),
            );
          },
        ),
      );

      final start = tester.getCenter(find.text('Home'));
      final end = tester.getCenter(find.text('Favorites'));

      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveTo(Offset.lerp(start, end, 0.5)!);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveTo(end);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 400));

      expect(selectedIndices, equals([2]));
      expect(currentIndex, equals(2));
    });

    testWidgets(
        'programmatic parent currentIndex updates animate without invoking onItemSelected',
        (WidgetTester tester) async {
      final List<int> selectedIndices = [];
      int currentIndex = 0;
      late StateSetter updateParent;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            updateParent = setState;
            return MaterialApp(
              home: Scaffold(
                bottomNavigationBar: LiquidGlassNavBar(
                  currentIndex: currentIndex,
                  onItemSelected: selectedIndices.add,
                  items: const [
                    LiquidNavItem(icon: Icons.home, label: 'Home'),
                    LiquidNavItem(icon: Icons.search, label: 'Search'),
                    LiquidNavItem(icon: Icons.favorite, label: 'Favorites'),
                    LiquidNavItem(icon: Icons.person, label: 'Profile'),
                  ],
                ),
              ),
            );
          },
        ),
      );

      // Programmatically change currentIndex from parent
      updateParent(() => currentIndex = 3);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(selectedIndices, isEmpty);

      // Verify visual indicator settled at Profile
      final profileSemantics = tester.getSemantics(find.text('Profile'));
      expect(profileSemantics.flagsCollection.isSelected,
          equals(ui.Tristate.isTrue));
    });
  });

  group('Pointer Tracking, Cancellation & Multi-Touch Regressions', () {
    test('multiple pointer events cannot interfere with active pointer gesture',
        () {
      final controller = LiquidGlassController(
        itemCount: 4,
        vsync: const TestVSync(),
        initialIndex: 0,
      );
      const totalWidth = 400.0;

      // Pointer 1 starts dragging from tab 0 to tab 2
      controller.handlePointerDown(
        const PointerDownEvent(
          pointer: 1,
          position: Offset(50, 30),
          timeStamp: Duration(milliseconds: 100),
        ),
        totalWidth,
      );
      controller.handlePointerMove(
        const PointerMoveEvent(
          pointer: 1,
          position: Offset(250, 30),
          timeStamp: Duration(milliseconds: 140),
        ),
        totalWidth,
      );
      expect(controller.continuousIndex, closeTo(2.0, 0.05));

      // Unrelated Pointer 2 tries down/move/up/cancel at tab 0 (x = 50)
      controller.handlePointerDown(
        const PointerDownEvent(
          pointer: 2,
          position: Offset(50, 30),
          timeStamp: Duration(milliseconds: 150),
        ),
        totalWidth,
      );
      controller.handlePointerMove(
        const PointerMoveEvent(
          pointer: 2,
          position: Offset(50, 30),
          timeStamp: Duration(milliseconds: 160),
        ),
        totalWidth,
      );
      int? spuriousSelection;
      controller.handlePointerUp(
        event: const PointerUpEvent(
          pointer: 2,
          position: Offset(50, 30),
          timeStamp: Duration(milliseconds: 170),
        ),
        totalWidth: totalWidth,
        onTabSelected: (idx) => spuriousSelection = idx,
      );
      controller.handlePointerCancel(
        const PointerCancelEvent(pointer: 2),
      );

      // Active pointer 1 must be completely unaffected
      expect(spuriousSelection, isNull);
      expect(controller.continuousIndex, closeTo(2.0, 0.05));
      expect(controller.gestureState, equals(LiquidNavGestureState.dragging));

      // Releasing pointer 1 completes the gesture normally
      int? finalSelection;
      controller.handlePointerUp(
        event: const PointerUpEvent(
          pointer: 1,
          position: Offset(250, 30),
          timeStamp: Duration(milliseconds: 180),
        ),
        totalWidth: totalWidth,
        onTabSelected: (idx) => finalSelection = idx,
      );
      expect(finalSelection, equals(2));
      expect(controller.selectedIndex, equals(2));

      controller.dispose();
    });

    testWidgets('pointer cancellation restores original selected index',
        (WidgetTester tester) async {
      final List<int> selectedIndices = [];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              onItemSelected: selectedIndices.add,
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.search, label: 'Search'),
                LiquidNavItem(icon: Icons.favorite, label: 'Favorites'),
              ],
            ),
          ),
        ),
      );

      final start = tester.getCenter(find.text('Home'));
      final middle = tester.getCenter(find.text('Favorites'));

      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveTo(middle);
      await tester.pump(const Duration(milliseconds: 16));

      // Cancel active gesture
      await gesture.cancel();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(selectedIndices, isEmpty);
      expect(
        tester.getSemantics(find.text('Home')).flagsCollection.isSelected,
        equals(ui.Tristate.isTrue),
      );
    });
  });

  group('Velocity Normalization & Drag Direction Regressions', () {
    test(
        'velocity and stretch are consistent across screen widths and tab counts',
        () {
      // Scenario A: 2 tabs, 240px width (tabWidth = 120px)
      final c2 = LiquidGlassController(itemCount: 2, vsync: const TestVSync());
      c2.handlePointerDown(
        const PointerDownEvent(
          position: Offset(60, 30),
          timeStamp: Duration(milliseconds: 100),
        ),
        240.0,
      );
      c2.handlePointerMove(
        const PointerMoveEvent(
          position: Offset(180, 30), // Moved 1 full tab in 100ms = 10 tabs/sec
          timeStamp: Duration(milliseconds: 200),
        ),
        240.0,
      );

      // Scenario B: 5 tabs, 300px width (tabWidth = 60px)
      final c5 = LiquidGlassController(itemCount: 5, vsync: const TestVSync());
      c5.handlePointerDown(
        const PointerDownEvent(
          position: Offset(30, 30),
          timeStamp: Duration(milliseconds: 100),
        ),
        300.0,
      );
      c5.handlePointerMove(
        const PointerMoveEvent(
          position: Offset(90, 30), // Moved 1 full tab in 100ms = 10 tabs/sec
          timeStamp: Duration(milliseconds: 200),
        ),
        300.0,
      );

      expect(c2.continuousIndex, closeTo(1.0, 0.01));
      expect(c5.continuousIndex, closeTo(1.0, 0.01));
      expect(c2.velocityX, closeTo(c5.velocityX, 0.001));
      expect(c2.stretch, closeTo(c5.stretch, 0.001));

      c2.dispose();
      c5.dispose();
    });

    test('short flicks and slow drags settle accurately in both directions',
        () {
      final controller = LiquidGlassController(
        itemCount: 4,
        vsync: const TestVSync(),
        initialIndex: 1,
      );
      const totalWidth = 400.0; // tabWidth = 100

      // 1. Short quick flick right from tab 1 (150) towards tab 2 (stopping at 185, i.e. 1.35)
      controller.handlePointerDown(
        const PointerDownEvent(
          position: Offset(150, 30),
          timeStamp: Duration(milliseconds: 100),
        ),
        totalWidth,
      );
      controller.handlePointerMove(
        const PointerMoveEvent(
          position: Offset(185, 30), // 0.35 tabs in 18ms ≈ 19.4 tabs/s
          timeStamp: Duration(milliseconds: 118),
        ),
        totalWidth,
      );
      int? flickRightResult;
      controller.handlePointerUp(
        event: const PointerUpEvent(
          position: Offset(185, 30),
          timeStamp: Duration(milliseconds: 120),
        ),
        totalWidth: totalWidth,
        onTabSelected: (i) => flickRightResult = i,
      );
      expect(flickRightResult, equals(2));

      // 2. Short quick flick left from tab 2 (250) towards tab 1 (stopping at 215, i.e. 1.65)
      controller.handlePointerDown(
        const PointerDownEvent(
          position: Offset(250, 30),
          timeStamp: Duration(milliseconds: 200),
        ),
        totalWidth,
      );
      controller.handlePointerMove(
        const PointerMoveEvent(
          position: Offset(215, 30), // -0.35 tabs in 18ms ≈ -19.4 tabs/s
          timeStamp: Duration(milliseconds: 218),
        ),
        totalWidth,
      );
      int? flickLeftResult;
      controller.handlePointerUp(
        event: const PointerUpEvent(
          position: Offset(215, 30),
          timeStamp: Duration(milliseconds: 220),
        ),
        totalWidth: totalWidth,
        onTabSelected: (i) => flickLeftResult = i,
      );
      expect(flickLeftResult, equals(1));

      // 3. Very slow long drag left from tab 1 (150) to slightly past boundary (45 -> index -0.05 -> 0)
      controller.handlePointerDown(
        const PointerDownEvent(
          position: Offset(150, 30),
          timeStamp: Duration(milliseconds: 300),
        ),
        totalWidth,
      );
      controller.handlePointerMove(
        const PointerMoveEvent(
          position: Offset(60, 30),
          timeStamp: Duration(milliseconds: 800),
        ),
        totalWidth,
      );
      int? slowDragResult;
      controller.handlePointerUp(
        event: const PointerUpEvent(
          position: Offset(60, 30),
          timeStamp: Duration(milliseconds: 820),
        ),
        totalWidth: totalWidth,
        onTabSelected: (i) => slowDragResult = i,
      );
      expect(slowDragResult, equals(0));

      controller.dispose();
    });
  });

  group('Layout Constraints & Platform Fallbacks', () {
    testWidgets('narrow parent constraints do not cause layout overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 1800);
      tester.view.devicePixelRatio = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180.0, // Much narrower than screen width (800px)
                child: LiquidGlassNavBar(
                  currentIndex: 0,
                  onItemSelected: (_) {},
                  items: const [
                    LiquidNavItem(icon: Icons.home, label: 'Home'),
                    LiquidNavItem(icon: Icons.search, label: 'Search'),
                    LiquidNavItem(icon: Icons.favorite, label: 'Favorites'),
                    LiquidNavItem(icon: Icons.person, label: 'Profile'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);

      final barBox = tester.getSize(find.byType(LiquidGlassNavBar));
      expect(barBox.width, lessThanOrEqualTo(180.0));
    });

    testWidgets(
        'haptic platform channel failures do not produce unhandled async exceptions',
        (WidgetTester tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method.startsWith('HapticFeedback')) {
          throw PlatformException(
            code: 'UNSUPPORTED',
            message: 'Haptics not available on this platform',
          );
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      int selected = 0;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                bottomNavigationBar: LiquidGlassNavBar(
                  currentIndex: selected,
                  enableHaptics: true,
                  onItemSelected: (index) => setState(() => selected = index),
                  items: const [
                    LiquidNavItem(icon: Icons.home, label: 'Home'),
                    LiquidNavItem(icon: Icons.search, label: 'Search'),
                    LiquidNavItem(icon: Icons.person, label: 'Profile'),
                  ],
                ),
              ),
            );
          },
        ),
      );

      final start = tester.getCenter(find.text('Home'));
      final end = tester.getCenter(find.text('Profile'));

      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveTo(end);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 400));

      expect(selected, equals(2));
      expect(tester.takeException(), isNull);
    });
  });

  group('Visual Integrity Regressions', () {
    test(
        'active glass lens renders clean white interior without grey halo behind icon',
        () async {
      const size = Size(160, 68);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final theme = LiquidGlassThemeData.light();
      final painter = LiquidIndicatorPainter(
        centerX: 80,
        centerY: 34,
        width: 78,
        height: 56,
        stretch: 1.0,
        velocityX: 0.0,
        pressDepth: 0.0,
        theme: theme,
      );

      painter.paint(canvas, size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(160, 68);
      final byteData =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      expect(byteData, isNotNull);

      int readPixelOffset(int x, int y) => (y * 160 + x) * 4;

      // Sample upper-center pixels inside the pill (where grey oval previously darkened pixels)
      for (final y in [18, 22, 26, 30, 34]) {
        final offset = readPixelOffset(80, y);
        final r = byteData!.getUint8(offset);
        final g = byteData.getUint8(offset + 1);
        final b = byteData.getUint8(offset + 2);
        final a = byteData.getUint8(offset + 3);

        // Must be bright, clean glass pill white (never darkened into a grey shade)
        expect(a, greaterThan(200),
            reason: 'Pill interior at y=$y must remain visible');
        expect(r, greaterThanOrEqualTo(235),
            reason: 'Red channel darkened at y=$y: rgb($r,$g,$b)');
        expect(g, greaterThanOrEqualTo(235),
            reason: 'Green channel darkened at y=$y: rgb($r,$g,$b)');
        expect(b, greaterThanOrEqualTo(235),
            reason: 'Blue channel darkened at y=$y: rgb($r,$g,$b)');
      }

      image.dispose();
      picture.dispose();
    });

    testWidgets(
        'inactive and active icons have no unwanted grey box or shadow decoration around icons',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.search, label: 'Search'),
              ],
            ),
          ),
        ),
      );

      // Verify inactive icon ancestor DecoratedBox/Container widgets have no grey box decorations
      final searchIcon = find.byIcon(Icons.search);
      expect(searchIcon, findsOneWidget);

      final decoratedAncestors = find.ancestor(
        of: searchIcon,
        matching: find.byType(DecoratedBox),
      );
      expect(decoratedAncestors, findsNothing);

      // Verify the active LiquidIndicatorPainter CustomPaint is present and rendering the lens
      final indicatorPaints = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is LiquidIndicatorPainter,
      );
      expect(indicatorPaints, findsOneWidget);
    });
  });
}
