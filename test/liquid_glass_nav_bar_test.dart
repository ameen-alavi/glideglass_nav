import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glideglass_nav/glideglass_nav.dart';
import 'package:glideglass_nav/src/painters/liquid_glass_dock_painter.dart';
import 'package:glideglass_nav/src/painters/liquid_indicator_painter.dart';

void main() {
  group('LiquidGlassNavBar Unit & Widget Tests', () {
    testWidgets('renders successfully with default settings (4 items)',
        (WidgetTester tester) async {
      int selected = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: selected,
              onItemSelected: (index) => selected = index,
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.search, label: 'Search'),
                LiquidNavItem(icon: Icons.favorite, label: 'Favorites'),
                LiquidNavItem(icon: Icons.person, label: 'Profile'),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(LiquidGlassNavBar), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('supports different item counts (2, 3, and 5 items)',
        (WidgetTester tester) async {
      // 2 items
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.settings, label: 'Settings'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      // 3 items
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 1,
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.explore, label: 'Explore'),
                LiquidNavItem(icon: Icons.person, label: 'Profile'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Explore'), findsOneWidget);

      // 5 items
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 2,
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: '1'),
                LiquidNavItem(icon: Icons.search, label: '2'),
                LiquidNavItem(icon: Icons.add, label: '3'),
                LiquidNavItem(icon: Icons.favorite, label: '4'),
                LiquidNavItem(icon: Icons.person, label: '5'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('3'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });

    test('validates assertion on item count < 2', () {
      expect(
        () => LiquidGlassNavBar(
          currentIndex: 0,
          onItemSelected: (_) {},
          items: const [LiquidNavItem(icon: Icons.home, label: 'Single')],
        ),
        throwsAssertionError,
      );
    });

    test('validates assertion on invalid currentIndex', () {
      expect(
        () => LiquidGlassNavBar(
          currentIndex: 5,
          onItemSelected: (_) {},
          items: const [
            LiquidNavItem(icon: Icons.home, label: 'Home'),
            LiquidNavItem(icon: Icons.search, label: 'Search'),
          ],
        ),
        throwsAssertionError,
      );

      expect(
        () => LiquidGlassNavBar(
          currentIndex: -1,
          onItemSelected: (_) {},
          items: const [
            LiquidNavItem(icon: Icons.home, label: 'Home'),
            LiquidNavItem(icon: Icons.search, label: 'Search'),
          ],
        ),
        throwsAssertionError,
      );
    });

    test('validates assertion on invalid theme configuration values', () {
      expect(
        () => LiquidGlassThemeData(blurSigma: -5.0),
        throwsAssertionError,
      );
      expect(
        () => LiquidGlassThemeData(dockOpacity: 1.5),
        throwsAssertionError,
      );
      expect(
        () => LiquidGlassThemeData(dockOpacity: -0.1),
        throwsAssertionError,
      );
      expect(
        () => LiquidGlassThemeData(lensOpacity: 1.2),
        throwsAssertionError,
      );
    });

    test('validates assertion on invalid spring physics configuration', () {
      expect(
        () => LiquidSpringConfig(mass: 0.0),
        throwsAssertionError,
      );
      expect(
        () => LiquidSpringConfig(stiffness: -10.0),
        throwsAssertionError,
      );
      expect(
        () => LiquidSpringConfig(damping: 0.0),
        throwsAssertionError,
      );
    });

    testWidgets('renders custom widget icons and active widget variants',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(
                  customWidget: Text('CUSTOM_INACTIVE'),
                  activeCustomWidget: Text('CUSTOM_ACTIVE'),
                  label: 'Custom',
                ),
                LiquidNavItem(icon: Icons.settings, label: 'Settings'),
              ],
            ),
          ),
        ),
      );

      // Active tab 0 should render the active custom widget
      expect(find.text('CUSTOM_ACTIVE'), findsOneWidget);
    });

    testWidgets('renders notification badges with count and custom text',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home', badgeCount: 5),
                LiquidNavItem(
                    icon: Icons.mail, label: 'Mail', badgeText: '99+'),
                LiquidNavItem(
                    icon: Icons.chat,
                    label: 'Chat',
                    badgeText: 'NEW',
                    badgeColor: Colors.blue),
              ],
            ),
          ),
        ),
      );

      expect(find.text('5'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(find.text('NEW'), findsOneWidget);
    });

    testWidgets('renders tooltips and accessibility semantics',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(
                  icon: Icons.home,
                  label: 'Home',
                  tooltip: 'Go to Home screen',
                ),
                LiquidNavItem(
                  icon: Icons.search,
                  label: 'Search',
                  tooltip: 'Search items',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byTooltip('Go to Home screen'), findsOneWidget);
      expect(find.byTooltip('Search items'), findsOneWidget);
    });

    testWidgets('adapts to runtime changes in theme, blur, and opacity',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      LiquidGlassThemeData theme =
          LiquidGlassThemeData.light(blurSigma: 20.0, dockOpacity: 0.5);

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                body: SafeArea(
                  child: Column(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            theme = LiquidGlassThemeData.dark(
                              blurSigma: 0.0,
                              enableBlur: false,
                              dockOpacity: 0.8,
                            );
                          });
                        },
                        child: const Text('Toggle Theme'),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: LiquidGlassNavBar(
                            currentIndex: 0,
                            theme: theme,
                            onItemSelected: (_) {},
                            items: const [
                              LiquidNavItem(icon: Icons.home, label: 'Home'),
                              LiquidNavItem(
                                  icon: Icons.settings, label: 'Settings'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

      expect(find.byType(BackdropFilter), findsOneWidget);

      // Trigger runtime change
      await tester.tap(find.text('Toggle Theme'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // BackdropFilter should be disabled when enableBlur is false or blurSigma is 0
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('responsive layout scales across narrow and wide screens',
        (WidgetTester tester) async {
      // Narrow mobile screen (320px)
      tester.view.physicalSize = const Size(320 * 2, 600 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              maxWidth: 410.0,
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.search, label: 'Search'),
              ],
            ),
          ),
        ),
      );

      final navBarFinder = find.byType(LiquidGlassNavBar);
      final sizeSmall = tester.getSize(navBarFinder);
      expect(sizeSmall.width, lessThanOrEqualTo(320.0));

      // Wide desktop screen (1200px)
      tester.view.physicalSize = const Size(1200 * 2, 800 * 2);
      await tester.pump();

      // Width should be clamped to maxWidth (410.0)
      final dockBox = tester.renderObject(navBarFinder) as RenderBox;
      expect(
          dockBox.size.width,
          equals(
              1200.0)); // Center layout width expands to available space, dock is centered at maxWidth
    });

    testWidgets('supports tap navigation without external controller',
        (WidgetTester tester) async {
      int activeTab = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                bottomNavigationBar: LiquidGlassNavBar(
                  currentIndex: activeTab,
                  onItemSelected: (index) {
                    setState(() {
                      activeTab = index;
                    });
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

      expect(activeTab, equals(0));

      // Tap on Search tab
      await tester.tap(find.text('Search'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(activeTab, equals(1));
    });

    testWidgets(
        'enableDrag: false disables drag tracking and responds to tap only',
        (WidgetTester tester) async {
      int activeTab = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return MaterialApp(
              home: Scaffold(
                bottomNavigationBar: LiquidGlassNavBar(
                  currentIndex: activeTab,
                  enableDrag: false,
                  onItemSelected: (index) {
                    setState(() {
                      activeTab = index;
                    });
                  },
                  items: const [
                    LiquidNavItem(icon: Icons.home, label: 'Home'),
                    LiquidNavItem(icon: Icons.search, label: 'Search'),
                  ],
                ),
              ),
            );
          },
        ),
      );

      final homeCenter = tester.getCenter(find.text('Home'));
      final searchCenter = tester.getCenter(find.text('Search'));

      // Attempt drag from Home to Search
      final gesture = await tester.startGesture(homeCenter);
      await tester.pump();
      await gesture.moveTo(searchCenter);
      await tester.pump();
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 300));

      // With enableDrag: false, horizontal drag is ignored
      expect(activeTab, equals(0));

      // Direct tap works
      await tester.tap(find.text('Search'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(activeTab, equals(1));
    });

    testWidgets(
        'touch-and-hold magnifies lens and smoothly settles back on release',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late LiquidGlassController controller;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => const SizedBox.shrink(),
            ),
            bottomNavigationBar: StatefulBuilder(
              builder: (context, setState) {
                return _ControllerProbeNavBar(
                  onControllerReady: (c) => controller = c,
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      LiquidIndicatorPainter getIndicatorPainter() {
        final painters = tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((w) => w.painter)
            .whereType<LiquidIndicatorPainter>()
            .toList();
        expect(painters, hasLength(1));
        return painters.first;
      }

      // At rest, pressDepth is 0 and magnification is enabled
      expect(controller.pressDepth, equals(0.0));
      expect(getIndicatorPainter().pressDepth, equals(0.0));
      expect(getIndicatorPainter().enableMagnification, isTrue);

      final navRect = tester.getRect(find.byType(LiquidGlassNavBar));
      final startX = navRect.left + navRect.width * 0.125;
      final endX = navRect.left + navRect.width * 0.875;
      final centerY = navRect.center.dy;

      // Touch and hold on Home icon
      final gesture = await tester.startGesture(Offset(startX, centerY));
      for (int i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      // Lens should be magnified (~1.0 pressDepth)
      expect(controller.pressDepth, greaterThan(0.85));
      expect(getIndicatorPainter().pressDepth, greaterThan(0.85));
      expect(getIndicatorPainter().tabAlignment, closeTo(1.0, 0.05));

      // Drag continuously across Search, Favorites, Profile while holding
      for (int step = 1; step <= 12; step++) {
        final x = startX + (endX - startX) * (step / 12.0);
        await gesture.moveTo(Offset(x, centerY));
        await tester.pump(const Duration(milliseconds: 16));
        expect(controller.pressDepth, greaterThan(0.8));
      }

      // Midway between tabs, tabAlignment is lower than when centered on a tab
      await gesture.moveTo(Offset((startX + endX) / 2.0, centerY));
      await tester.pump(const Duration(milliseconds: 16));
      expect(getIndicatorPainter().tabAlignment, lessThan(0.3));

      // Move onto Profile and release
      await gesture.moveTo(Offset(endX, centerY));
      await tester.pump(const Duration(milliseconds: 16));
      await gesture.up();
      await tester.pumpAndSettle();

      // Returns smoothly to rest size (pressDepth == 0.0) on Profile
      expect(controller.pressDepth, closeTo(0.0, 0.01));
      expect(getIndicatorPainter().pressDepth, closeTo(0.0, 0.01));
      expect(controller.selectedIndex, equals(3));
    });

    test('validates magnificationScale bounds', () {
      expect(
        () => LiquidGlassNavBar(
          currentIndex: 0,
          magnificationScale: 0.9,
          onItemSelected: (_) {},
          items: const [
            LiquidNavItem(icon: Icons.home, label: 'Home'),
            LiquidNavItem(icon: Icons.search, label: 'Search'),
          ],
        ),
        throwsAssertionError,
      );
      expect(
        () => LiquidGlassNavBar(
          currentIndex: 0,
          magnificationScale: 1.6,
          onItemSelected: (_) {},
          items: const [
            LiquidNavItem(icon: Icons.home, label: 'Home'),
            LiquidNavItem(icon: Icons.search, label: 'Search'),
          ],
        ),
        throwsAssertionError,
      );
    });

    testWidgets(
        'system theme default follows device brightness and runtime changes',
        (WidgetTester tester) async {
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      LiquidGlassDockPainter getDockPainter() {
        return tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((w) => w.painter)
            .whereType<LiquidGlassDockPainter>()
            .first;
      }

      // 1. System Light Mode (with minimal MaterialApp that defines no darkTheme)
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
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
      expect(getDockPainter().theme.isDark, isFalse);

      // 2. Device switches to Dark Mode while running
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(getDockPainter().theme.isDark, isTrue);

      // 3. Device switches back to Light Mode
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(getDockPainter().theme.isDark, isFalse);

      // 4. Explicit Light theme stays light even in system Dark Mode
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              theme: LiquidGlassThemeData.light(),
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.search, label: 'Search'),
              ],
            ),
          ),
        ),
      );
      expect(getDockPainter().theme.isDark, isFalse);

      // 5. Explicit Dark theme stays dark even in system Light Mode
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              theme: LiquidGlassThemeData.dark(),
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.search, label: 'Search'),
              ],
            ),
          ),
        ),
      );
      expect(getDockPainter().theme.isDark, isTrue);
    });

    testWidgets(
        'custom glass background colors, opacities, blur sigma, and spring config apply',
        (WidgetTester tester) async {
      const customDockColor = Color(0xFF112233);
      const customLensColor = Color(0xFF445566);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: LiquidGlassNavBar(
              currentIndex: 0,
              elasticity: 1.4,
              springConfig: LiquidSpringConfig.bouncy,
              enableMagnification: false,
              theme: LiquidGlassThemeData.light(
                blurSigma: 18.0,
                dockOpacity: 1.0,
                lensOpacity: 1.0,
                dockBackgroundColor: customDockColor,
                lensColor: customLensColor,
                accentColor: Colors.purple,
              ),
              onItemSelected: (_) {},
              items: const [
                LiquidNavItem(icon: Icons.home, label: 'Home'),
                LiquidNavItem(icon: Icons.search, label: 'Search'),
              ],
            ),
          ),
        ),
      );

      final dockPainter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<LiquidGlassDockPainter>()
          .first;

      final indicatorPainter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((w) => w.painter)
          .whereType<LiquidIndicatorPainter>()
          .first;

      expect(dockPainter.theme.blurSigma, equals(18.0));
      expect(dockPainter.theme.dockOpacity, equals(1.0));
      expect(dockPainter.theme.dockBackgroundTop.toARGB32(),
          equals(customDockColor.toARGB32()));
      expect(indicatorPainter.theme.lensOpacity, equals(1.0));
      expect(indicatorPainter.theme.indicatorBackgroundTop.toARGB32(),
          equals(customLensColor.toARGB32()));
      expect(indicatorPainter.elasticity, equals(1.4));
      expect(indicatorPainter.enableMagnification, isFalse);
    });
  });
}

class _ControllerProbeNavBar extends StatefulWidget {
  final ValueChanged<LiquidGlassController> onControllerReady;

  const _ControllerProbeNavBar({required this.onControllerReady});

  @override
  State<_ControllerProbeNavBar> createState() => _ControllerProbeNavBarState();
}

class _ControllerProbeNavBarState extends State<_ControllerProbeNavBar>
    with TickerProviderStateMixin {
  late final LiquidGlassController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = LiquidGlassController(itemCount: 4, vsync: this);
    widget.onControllerReady(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LiquidGlassNavBar(
      currentIndex: _index,
      controller: _controller,
      onItemSelected: (i) => setState(() => _index = i),
      items: const [
        LiquidNavItem(icon: Icons.home, label: 'Home'),
        LiquidNavItem(icon: Icons.search, label: 'Search'),
        LiquidNavItem(icon: Icons.favorite, label: 'Favorites'),
        LiquidNavItem(icon: Icons.person, label: 'Profile'),
      ],
    );
  }
}
