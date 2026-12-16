# glideglass_nav

A premium, Apple-inspired **Liquid Glass** bottom navigation bar for Flutter.

Features real-time background blur, glossy reflections, dynamic liquid squash-and-stretch morphing, iOS-style touch-and-hold magnification, and continuous finger-following drag interaction.

---

## Features

- **Continuous Draggable Navigation**: Touch and slide horizontally across tabs while the liquid glass lens smoothly follows your finger in real time.
- **iOS-Style Touch & Hold Magnification**: The glass lens subtly enlarges with elastic spring feedback when touched and held, responds smoothly while dragging across items, and settles gracefully back to rest on release.
- **Dynamic Liquid Morphing**: Volume-conserving squash-and-stretch geometry with velocity streaks and organic tilt based on pointer speed.
- **Translucent Optical Glass**: Real-time Gaussian background blur (`BackdropFilter`), chamfered rim highlights, convex specular glare, and ambient depth shadows.
- **Critically Damped Spring Physics**: Settles gracefully into resting positions with customizable mass, stiffness, and damping (`LiquidSpringConfig`).
- **Light, Dark & System Appearance**: Automatically follows the device's system Light/Dark mode by default and reacts to runtime system appearance changes, or can be explicitly set to Light or Dark mode.
- **Customizable Destinations**: Supports standard `IconData` as well as custom Flutter `Widget`s (e.g., SVGs, asset images, custom widgets), badges, and tooltips.
- **Zero External Dependencies**: Pure Flutter SDK implementation.

---

## Getting Started

Add `glideglass_nav` to your `pubspec.yaml`:

```yaml
dependencies:
  glideglass_nav: ^0.1.0
```

Import the package:

```dart
import 'package:glideglass_nav/glideglass_nav.dart';
```

---

## Usage Examples

### 1. Basic Usage (Default System Theme)

When `theme` is omitted (or `LiquidGlassThemeData.system()` is used), `LiquidGlassNavBar` automatically follows the device's current Light or Dark mode and updates dynamically if the system appearance changes while the app is running.

```dart
import 'package:flutter/material.dart';
import 'package:glideglass_nav/glideglass_nav.dart';

class MyScaffold extends StatefulWidget {
  const MyScaffold({super.key});

  @override
  State<MyScaffold> createState() => _MyScaffoldState();
}

class _MyScaffoldState extends State<MyScaffold> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Extends background content underneath the floating glass dock
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          Center(child: Text('Home')),
          Center(child: Text('Search')),
          Center(child: Text('Favorites')),
          Center(child: Text('Profile')),
        ],
      ),
      bottomNavigationBar: LiquidGlassNavBar(
        currentIndex: _currentIndex,
        onItemSelected: (index) => setState(() => _currentIndex = index),
        items: const [
          LiquidNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
          LiquidNavItem(icon: Icons.search, label: 'Search'),
          LiquidNavItem(icon: Icons.favorite_border, activeIcon: Icons.favorite, label: 'Favorites', badgeCount: 3),
          LiquidNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile'),
        ],
      ),
    );
  }
}
```

---

### 2. Explicit Light Theme

Force Light appearance regardless of the device's system setting:

```dart
LiquidGlassNavBar(
  currentIndex: _currentIndex,
  onItemSelected: (index) => setState(() => _currentIndex = index),
  theme: LiquidGlassThemeData.light(
    accentColor: const Color(0xFF007AFF),
  ),
  items: [...],
)
```

---

### 3. Explicit Dark Theme

Force Dark appearance regardless of the device's system setting:

```dart
LiquidGlassNavBar(
  currentIndex: _currentIndex,
  onItemSelected: (index) => setState(() => _currentIndex = index),
  theme: LiquidGlassThemeData.dark(
    accentColor: const Color(0xFFFF2D55),
    activeLabelColor: Colors.white,
    inactiveIconColor: Colors.white54,
  ),
  items: [...],
)
```

---

### 4. Custom Background Blur, Glass Colors & Translucency

Customize blur intensity, disable blur completely, or adjust dock and lens translucency and tint colors via `LiquidGlassThemeData`:

```dart
LiquidGlassNavBar(
  currentIndex: _currentIndex,
  onItemSelected: (index) => setState(() => _currentIndex = index),
  theme: LiquidGlassThemeData(
    themeMode: ThemeMode.system, // Or ThemeMode.light / ThemeMode.dark
    enableBlur: true,
    blurSigma: 32.0,
    dockOpacity: 0.62,
    lensOpacity: 0.94,
    dockBackgroundColor: const Color(0xFFEAF2FF),
    lensColor: Colors.white,
    accentColor: const Color(0xFF5856D6),
  ),
  items: [...],
)
```

To disable `BackdropFilter` blur on performance-constrained devices while keeping translucent glass fills:

```dart
LiquidGlassThemeData(
  enableBlur: false,
  dockOpacity: 0.78,
)
```

---

### 5. Custom Liquid Elasticity, Magnification & Spring Physics

Configure liquid morphing elasticity, touch-and-hold magnification, and settling spring physics (`LiquidSpringConfig.standard`, `LiquidSpringConfig.bouncy`, `LiquidSpringConfig.firm`, or custom `mass`, `stiffness`, and `damping`):

```dart
LiquidGlassNavBar(
  currentIndex: _currentIndex,
  onItemSelected: (index) => setState(() => _currentIndex = index),
  elasticity: 1.25, // Multiplier for liquid stretch & organic droplet shift
  enableMagnification: true,
  magnificationScale: 1.13, // Subtle iOS-style touch-and-hold lens enlargement
  enableDrag: true,
  enableHaptics: true,
  springConfig: const LiquidSpringConfig(
    mass: 1.0,
    stiffness: 280.0,
    damping: 18.0,
  ),
  items: [...],
)
```

Or use a built-in preset:

```dart
springConfig: LiquidSpringConfig.bouncy,
```

---

### 6. Custom Widget Icons & Notification Badges

```dart
LiquidNavItem(
  customWidget: Image.asset('assets/icons/cube.png', width: 24, height: 24),
  activeCustomWidget: Image.asset('assets/icons/cube_active.png', width: 24, height: 24),
  label: '3D Space',
  badgeText: 'NEW',
  badgeColor: Colors.blueAccent,
  tooltip: 'Explore 3D models',
)
```

---

### 7. Optional External Controller

For basic navigation, no external controller is required. If you want programmatic transitions or synchronized external progress updates, you can optionally provide a `LiquidGlassController`:

```dart
late final LiquidGlassController _navController;

@override
void initState() {
  super.initState();
  _navController = LiquidGlassController(
    itemCount: 4,
    vsync: this,
  );
}
```

---

### 8. Widget & Theme Options Overview

| Property | Where | Default | Description |
|---|---|---|---|
| `items` | `LiquidGlassNavBar` | *Required* | List of 2+ `LiquidNavItem` destinations. |
| `currentIndex` | `LiquidGlassNavBar` | *Required* | Currently active tab index. |
| `onItemSelected` | `LiquidGlassNavBar` | *Required* | Called when a tab is tapped or drag-settled. |
| `theme` | `LiquidGlassNavBar` | `null` | `LiquidGlassThemeData` (defaults to system light/dark). |
| `springConfig` | `LiquidGlassNavBar` | `standard` | Spring physics (`standard`, `bouncy`, `firm`, or custom). |
| `elasticity` | `LiquidGlassNavBar` | `1.0` | Stretch & droplet morph multiplier. |
| `enableDrag` | `LiquidGlassNavBar` | `true` | Enables continuous horizontal finger-following drag. |
| `enableHaptics` | `LiquidGlassNavBar` | `true` | Enables haptic feedback on supported mobile devices. |
| `enableMagnification` | `LiquidGlassNavBar` | `true` | Enables iOS-style touch-and-hold lens magnification. |
| `magnificationScale` | `LiquidGlassNavBar` | `1.13` | Peak scale multiplier when pressed (`1.0`–`1.5`). |
| `height` / `maxWidth` / `margin` | `LiquidGlassNavBar` | `68.0` / `410.0` / `null` | Floating dock geometry & outer padding. |
| `controller` | `LiquidGlassNavBar` | `null` | Optional external `LiquidGlassController`. |
| `themeMode` / `brightness` | `LiquidGlassThemeData` | `ThemeMode.system` | Light, Dark, or automatic System brightness. |
| `enableBlur` / `blurSigma` | `LiquidGlassThemeData` | `true` / `26.0` | Backdrop Gaussian blur toggle & intensity. |
| `dockOpacity` / `lensOpacity` | `LiquidGlassThemeData` | `0.58` / `0.92` | Dock and lens translucency (`0.0`–`1.0`). |
| `dockBackgroundColor` / `lensColor` | `LiquidGlassThemeData` | `null` | Optional tint color overrides for dock & lens. |
| `accentColor` | `LiquidGlassThemeData` | `0xFF007AFF` | Active highlight and glow accent color. |

---

## Platform Support

`glideglass_nav` is implemented in pure Flutter/Dart with zero native platform dependencies.

| Platform | Status | Backdrop Blur | Haptics | Touch & Drag |
|---|---|---|---|---|
| **iOS / iPadOS** | Tested (Physical iPhone & Simulator) | Hardware Metal blur | Taptic Engine | Native touch drag |
| **Android** | Tested (Pixel 8 Emulator) | Supported (Skia / Impeller) | Vibration actuator | Touch drag |
| **macOS** | Tested (Desktop) | Hardware Metal blur | Safe no-op | Trackpad & mouse drag with cursor feedback |
| **Web** | Tested (Chrome) | CanvasKit / Wasm | Safe no-op | Mouse & touch drag with cursor feedback |
| **Windows** | Supported (Pure Flutter) | DirectX Skia | Safe no-op | Mouse & touch drag with cursor feedback |
| **Linux** | Supported (Pure Flutter) | OpenGL/Vulkan Skia | Safe no-op | Mouse & touch drag with cursor feedback |
