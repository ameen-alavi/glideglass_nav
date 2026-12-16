import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glideglass_nav/glideglass_nav.dart';

class LiquidNavTestHarness extends StatefulWidget {
  const LiquidNavTestHarness({super.key});

  @override
  State<LiquidNavTestHarness> createState() => _LiquidNavTestHarnessState();
}

class _LiquidNavTestHarnessState extends State<LiquidNavTestHarness>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late final PageController _pageController;
  late final LiquidGlassController _navController;
  bool _isPageAnimating = false;

  static const List<LiquidNavItem> _items = [
    LiquidNavItem(icon: Icons.home, label: 'Home'),
    LiquidNavItem(icon: Icons.search, label: 'Search'),
    LiquidNavItem(icon: Icons.favorite, label: 'Favorites', badgeCount: 3),
    LiquidNavItem(icon: Icons.person, label: 'Profile'),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    _navController = LiquidGlassController(
      itemCount: _items.length,
      vsync: this,
      initialIndex: _currentIndex,
    );
    _pageController.addListener(_onPageScroll);
  }

  void _onPageScroll() {
    if (_navController.gestureState != LiquidNavGestureState.idle ||
        _isPageAnimating) {
      return;
    }
    if (_pageController.hasClients && _pageController.page != null) {
      _navController.setContinuousIndexFromPage(_pageController.page!);
    }
  }

  void _handleTabSelected(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });

    _isPageAnimating = true;
    _pageController
        .animateToPage(
      index,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    )
        .then((_) {
      _isPageAnimating = false;
    });
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    _navController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Stack(
          children: [
            PageView(
              controller: _pageController,
              onPageChanged: (index) {
                if (_isPageAnimating ||
                    _navController.gestureState != LiquidNavGestureState.idle) {
                  return;
                }
                if (_currentIndex != index) {
                  setState(() {
                    _currentIndex = index;
                  });
                }
              },
              children: const [
                Center(child: Text('Page 0')),
                Center(child: Text('Page 1')),
                Center(child: Text('Page 2')),
                Center(child: Text('Page 3')),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LiquidGlassNavBar(
                items: _items,
                currentIndex: _currentIndex,
                controller: _navController,
                onItemSelected: _handleTabSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  Future<void> setupApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LiquidNavTestHarness());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Offset getTabCenter(WidgetTester tester, int tabIndex) {
    final navBarFinder = find.byType(LiquidGlassNavBar);
    final navBarRect = tester.getRect(navBarFinder);
    final tabWidth = navBarRect.width / 4.0;
    final tabCenterX = navBarRect.left + (tabWidth * (tabIndex + 0.5));
    final tabCenterY = navBarRect.center.dy;
    return Offset(tabCenterX, tabCenterY);
  }

  group('Liquid Glass Drag Interaction Scenarios', () {
    // Scenario 1: Home -> Search
    testWidgets('1. Home -> Search drag tracks and settles without glitches',
        (WidgetTester tester) async {
      await setupApp(tester);
      final navBarFinder = find.byType(LiquidGlassNavBar);

      final start = getTabCenter(tester, 0); // Home
      final target = getTabCenter(tester, 1); // Search

      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 16));

      // Drag smoothly to Search
      for (int i = 1; i <= 5; i++) {
        final current = Offset.lerp(start, target, i / 5.0)!;
        await gesture.moveTo(current);
        await tester.pump(const Duration(milliseconds: 16));
        final controller =
            tester.widget<LiquidGlassNavBar>(navBarFinder).controller!;
        // Indicator should remain between 0.0 and 1.2
        expect(controller.continuousIndex, inInclusiveRange(-0.1, 1.2));
      }

      await gesture.up();

      // Settle
      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final navBar = tester.widget<LiquidGlassNavBar>(navBarFinder);
        expect(navBar.currentIndex, equals(1));
        expect(navBar.controller!.selectedIndex, equals(1));
      }

      final controller =
          tester.widget<LiquidGlassNavBar>(navBarFinder).controller!;
      expect(controller.continuousIndex, closeTo(1.0, 0.05));
    });

    // Scenario 2: Home -> Favorites
    testWidgets(
        '2. Home -> Favorites drag tracks and settles directly without jumping',
        (WidgetTester tester) async {
      await setupApp(tester);
      final navBarFinder = find.byType(LiquidGlassNavBar);

      final start = getTabCenter(tester, 0); // Home
      final target = getTabCenter(tester, 2); // Favorites

      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 16));

      // Drag across towards Favorites
      for (int i = 1; i <= 6; i++) {
        final current = Offset.lerp(start, target, i / 6.0)!;
        await gesture.moveTo(current);
        await tester.pump(const Duration(milliseconds: 16));
      }

      await gesture.up();

      // Check settle frames: should stay on tab 2 and not regress to tab 1
      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final navBar = tester.widget<LiquidGlassNavBar>(navBarFinder);
        expect(navBar.currentIndex, equals(2));
        expect(navBar.controller!.selectedIndex, equals(2));
      }

      final controller =
          tester.widget<LiquidGlassNavBar>(navBarFinder).controller!;
      expect(controller.continuousIndex, closeTo(2.0, 0.05));
    });

    // Scenario 3: Home -> Profile (slow drag)
    testWidgets(
        '3. Home -> Profile (slow drag) tracks continuously across all tabs',
        (WidgetTester tester) async {
      await setupApp(tester);
      final navBarFinder = find.byType(LiquidGlassNavBar);

      final start = getTabCenter(tester, 0); // Home
      final target = getTabCenter(tester, 3); // Profile

      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 16));

      // Slow drag across 20 intermediate points
      double prevIndex = -0.1;
      for (int i = 1; i <= 20; i++) {
        final current = Offset.lerp(start, target, i / 20.0)!;
        await gesture.moveTo(current);
        await tester.pump(const Duration(milliseconds: 25));
        final controller =
            tester.widget<LiquidGlassNavBar>(navBarFinder).controller!;
        // Monotonically increasing continuous index
        expect(
            controller.continuousIndex, greaterThanOrEqualTo(prevIndex - 0.05));
        prevIndex = controller.continuousIndex;
      }

      await gesture.up();

      // During settle, should remain at 3 with no backward jumps
      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final navBar = tester.widget<LiquidGlassNavBar>(navBarFinder);
        expect(navBar.currentIndex, equals(3));
        expect(navBar.controller!.selectedIndex, equals(3));
        expect(navBar.controller!.continuousIndex, greaterThanOrEqualTo(2.8));
      }

      final controller =
          tester.widget<LiquidGlassNavBar>(navBarFinder).controller!;
      expect(controller.continuousIndex, closeTo(3.0, 0.05));
    });

    // Scenario 4: Home -> Profile (fast drag)
    testWidgets(
        '4. Home -> Profile (fast drag) settles directly to Profile without visiting Favorites',
        (WidgetTester tester) async {
      await setupApp(tester);
      final navBarFinder = find.byType(LiquidGlassNavBar);

      final start = getTabCenter(tester, 0); // Home
      final target = getTabCenter(tester, 3); // Profile

      final gesture = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 16));

      // Rapid flick / drag in 3 quick frames
      await gesture.moveTo(Offset.lerp(start, target, 0.4)!);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveTo(Offset.lerp(start, target, 0.8)!);
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.moveTo(target);
      await tester.pump(const Duration(milliseconds: 16));

      await gesture.up();

      // Verify that continuousIndex never regresses backwards towards Favorites (index 2)
      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final navBar = tester.widget<LiquidGlassNavBar>(navBarFinder);
        expect(navBar.currentIndex, equals(3));
        expect(navBar.controller!.selectedIndex, equals(3));
        expect(
          navBar.controller!.continuousIndex,
          greaterThanOrEqualTo(2.85),
          reason: 'continuousIndex must not drop down towards Favorites (~2.0)',
        );
      }

      final controller =
          tester.widget<LiquidGlassNavBar>(navBarFinder).controller!;
      expect(controller.continuousIndex, closeTo(3.0, 0.05));
    });

    // Scenario 5: Profile -> Home (fast drag)
    testWidgets(
        '5. Profile -> Home (fast drag) settles directly to Home without reverse jump',
        (WidgetTester tester) async {
      await setupApp(tester);
      final navBarFinder = find.byType(LiquidGlassNavBar);

      // Start at Profile by tapping it first
      final profilePos = getTabCenter(tester, 3);
      final homePos = getTabCenter(tester, 0);

      final tapGesture = await tester.startGesture(profilePos);
      await tester.pump(const Duration(milliseconds: 16));
      await tapGesture.up();

      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(tester.widget<LiquidGlassNavBar>(navBarFinder).currentIndex,
          equals(3));

      // Now fast drag from Profile to Home
      final dragGesture = await tester.startGesture(profilePos);
      await tester.pump(const Duration(milliseconds: 16));

      await dragGesture.moveTo(Offset.lerp(profilePos, homePos, 0.4)!);
      await tester.pump(const Duration(milliseconds: 16));
      await dragGesture.moveTo(Offset.lerp(profilePos, homePos, 0.8)!);
      await tester.pump(const Duration(milliseconds: 16));
      await dragGesture.moveTo(homePos);
      await tester.pump(const Duration(milliseconds: 16));

      await dragGesture.up();

      // Settle frames: continuousIndex must settle at 0 without jumping forward to Search or Favorites
      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final navBar = tester.widget<LiquidGlassNavBar>(navBarFinder);
        expect(navBar.currentIndex, equals(0));
        expect(navBar.controller!.selectedIndex, equals(0));
        expect(navBar.controller!.continuousIndex, lessThanOrEqualTo(0.2));
      }

      final controller =
          tester.widget<LiquidGlassNavBar>(navBarFinder).controller!;
      expect(controller.continuousIndex, closeTo(0.0, 0.05));
    });

    // Scenario 6: Search -> Profile (fast drag)
    testWidgets('6. Search -> Profile (fast drag) settles directly to Profile',
        (WidgetTester tester) async {
      await setupApp(tester);
      final navBarFinder = find.byType(LiquidGlassNavBar);

      // Start at Search (1)
      final searchPos = getTabCenter(tester, 1);
      final profilePos = getTabCenter(tester, 3);

      final tapGesture = await tester.startGesture(searchPos);
      await tester.pump(const Duration(milliseconds: 16));
      await tapGesture.up();

      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(tester.widget<LiquidGlassNavBar>(navBarFinder).currentIndex,
          equals(1));

      // Fast drag from Search (1) to Profile (3)
      final dragGesture = await tester.startGesture(searchPos);
      await tester.pump(const Duration(milliseconds: 16));

      await dragGesture.moveTo(Offset.lerp(searchPos, profilePos, 0.5)!);
      await tester.pump(const Duration(milliseconds: 16));
      await dragGesture.moveTo(profilePos);
      await tester.pump(const Duration(milliseconds: 16));

      await dragGesture.up();

      for (int i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final navBar = tester.widget<LiquidGlassNavBar>(navBarFinder);
        expect(navBar.currentIndex, equals(3));
        expect(navBar.controller!.selectedIndex, equals(3));
        expect(navBar.controller!.continuousIndex, greaterThanOrEqualTo(2.8));
      }

      final controller =
          tester.widget<LiquidGlassNavBar>(navBarFinder).controller!;
      expect(controller.continuousIndex, closeTo(3.0, 0.05));
    });
  });
}
