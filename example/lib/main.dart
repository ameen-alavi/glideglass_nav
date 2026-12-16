import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:glideglass_nav/glideglass_nav.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'theme/app_theme.dart';
import 'theme/glass_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Set transparent system navigation overlays for seamless edge-to-edge mobile look
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  runApp(const LiquidGlassDemoApp());
}

class LiquidGlassDemoApp extends StatefulWidget {
  const LiquidGlassDemoApp({super.key});

  @override
  State<LiquidGlassDemoApp> createState() => _LiquidGlassDemoAppState();
}

class _LiquidGlassDemoAppState extends State<LiquidGlassDemoApp> {
  GlassThemeData _glassTheme = const GlassThemeData();

  void _updateTheme(GlassThemeData newTheme) {
    setState(() {
      _glassTheme = newTheme;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassTheme(
      data: _glassTheme,
      child: MaterialApp(
        title: 'Liquid Glass Navigation',
        debugShowCheckedModeBanner: false,
        themeMode: _glassTheme.isDark ? ThemeMode.dark : ThemeMode.light,
        theme: AppTheme.lightTheme(_glassTheme.accentColor),
        darkTheme: AppTheme.darkTheme(_glassTheme.accentColor),
        home: MainNavigationScaffold(
          glassTheme: _glassTheme,
          onThemeChanged: _updateTheme,
        ),
      ),
    );
  }
}

class MainNavigationScaffold extends StatefulWidget {
  final GlassThemeData glassTheme;
  final ValueChanged<GlassThemeData> onThemeChanged;

  const MainNavigationScaffold({
    super.key,
    required this.glassTheme,
    required this.onThemeChanged,
  });

  @override
  State<MainNavigationScaffold> createState() => _MainNavigationScaffoldState();
}

class _MainNavigationScaffoldState extends State<MainNavigationScaffold> {
  static const List<LiquidNavItem> _navItems = [
    LiquidNavItem(
      icon: CupertinoIcons.house,
      activeIcon: CupertinoIcons.house_fill,
      label: 'Home',
    ),
    LiquidNavItem(
      icon: CupertinoIcons.search,
      activeIcon: CupertinoIcons.search,
      label: 'Search',
    ),
    LiquidNavItem(
      icon: CupertinoIcons.heart,
      activeIcon: CupertinoIcons.heart_fill,
      label: 'Favorites',
      badgeCount: 3,
    ),
    LiquidNavItem(
      icon: CupertinoIcons.person_crop_circle,
      activeIcon: CupertinoIcons.person_crop_circle_fill,
      label: 'Profile',
    ),
  ];

  int _currentIndex = 0;

  void _handleTabSelected(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody:
          true, // Content extends all the way to bottom edge under glass
      body: Stack(
        children: [
          // 1. Immediate Tab Screen Switching (no directional slide transition)
          IndexedStack(
            index: _currentIndex,
            children: [
              const HomeScreen(),
              const SearchScreen(),
              const FavoritesScreen(),
              ProfileScreen(
                glassTheme: widget.glassTheme,
                onThemeChanged: widget.onThemeChanged,
              ),
            ],
          ),

          // 2. Floating Liquid Glass Bottom Navigation Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: LiquidGlassNavBar(
              items: _navItems,
              currentIndex: _currentIndex,
              onItemSelected: _handleTabSelected,
              elasticity: widget.glassTheme.elasticity,
              enableHaptics: widget.glassTheme.enableHaptics,
              theme: LiquidGlassThemeData(
                themeMode:
                    widget.glassTheme.isDark ? ThemeMode.dark : ThemeMode.light,
                blurSigma: widget.glassTheme.blurSigma,
                dockOpacity: widget.glassTheme.dockOpacity,
                accentColor: widget.glassTheme.accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
