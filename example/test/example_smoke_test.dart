import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glideglass_nav/glideglass_nav.dart';
import 'package:glideglass_nav_example/main.dart';

void main() {
  Future<void> pumpExample(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LiquidGlassDemoApp());
    await tester.pumpAndSettle();
  }

  testWidgets(
      'GlideGlassNav Example App switches screens immediately without PageView sliding',
      (WidgetTester tester) async {
    await pumpExample(tester);

    expect(find.byType(LiquidGlassNavBar), findsOneWidget);
    expect(find.byType(IndexedStack), findsOneWidget);
    expect(find.byType(PageView), findsNothing);

    IndexedStack getStack() =>
        tester.widget<IndexedStack>(find.byType(IndexedStack));
    LiquidGlassNavBar getNavBar() =>
        tester.widget<LiquidGlassNavBar>(find.byType(LiquidGlassNavBar));

    expect(getStack().index, equals(0));
    expect(getNavBar().currentIndex, equals(0));

    // Home -> Search (immediate screen switch on single pump)
    await tester.tap(find.text('Search'));
    await tester.pump();
    expect(getStack().index, equals(1));
    expect(getNavBar().currentIndex, equals(1));
    await tester.pumpAndSettle();

    // Search -> Favorites
    await tester.tap(find.text('Favorites'));
    await tester.pump();
    expect(getStack().index, equals(2));
    expect(getNavBar().currentIndex, equals(2));
    await tester.pumpAndSettle();

    // Favorites -> Profile
    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(getStack().index, equals(3));
    expect(getNavBar().currentIndex, equals(3));
    await tester.pumpAndSettle();

    // Profile -> Home
    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(getStack().index, equals(0));
    expect(getNavBar().currentIndex, equals(0));
    await tester.pumpAndSettle();

    // Home -> Profile directly
    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(getStack().index, equals(3));
    expect(getNavBar().currentIndex, equals(3));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'GlideGlassNav Example App supports continuous drag across all 4 tabs',
      (WidgetTester tester) async {
    await pumpExample(tester);

    final navBarFinder = find.byType(LiquidGlassNavBar);
    final navRect = tester.getRect(navBarFinder);
    final start = Offset(navRect.left + navRect.width * 0.125, navRect.center.dy);
    final end = Offset(navRect.left + navRect.width * 0.875, navRect.center.dy);

    final gesture = await tester.startGesture(start);
    await tester.pump(const Duration(milliseconds: 50));

    await gesture.moveTo(Offset.lerp(start, end, 0.35)!);
    await tester.pump(const Duration(milliseconds: 32));
    await gesture.moveTo(Offset.lerp(start, end, 0.7)!);
    await tester.pump(const Duration(milliseconds: 32));
    await gesture.moveTo(end);
    await tester.pump(const Duration(milliseconds: 32));

    await gesture.up();
    await tester.pump();

    expect(
      tester.widget<IndexedStack>(find.byType(IndexedStack)).index,
      equals(3),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<LiquidGlassNavBar>(navBarFinder).currentIndex,
      equals(3),
    );
  });
}
