# Changelog

## 0.1.0

Initial release of `glideglass_nav`.

### Features
- **Continuous Draggable Navigation**: Real-time horizontal finger-following drag tracking across tabs (`enableDrag`).
- **iOS-Style Touch & Hold Magnification**: Elastic spring lens magnification on touch-and-hold and drag (`enableMagnification`, `magnificationScale`).
- **Dynamic Liquid Morphing**: Volume-conserving squash-and-stretch geometry with velocity streaks and organic tilt (`elasticity`).
- **Optical Glass Rendering**: Real-time Gaussian background blur (`enableBlur`, `blurSigma`), specular glare, chamfered rim highlights, and ambient floating shadows.
- **Spring Settling Physics**: Critically damped spring simulation with `LiquidSpringConfig.standard`, `.bouncy`, `.firm`, and custom `mass`, `stiffness`, and `damping`.
- **Light, Dark & System Themes**: `LiquidGlassThemeData` with `ThemeMode.system` default automatic device brightness detection, `.light()`, `.dark()`, `.system()`, and customizable dock/lens opacities and colors (`dockOpacity`, `lensOpacity`, `dockBackgroundColor`, `lensColor`, `accentColor`).
- **Custom Destinations & Badges**: `LiquidNavItem` supporting standard `IconData` or custom `Widget` icons, active variants, numeric/text badges, and tooltips.
- **Cross-Platform Pure Flutter**: Tested on iOS (physical iPhone & Simulator), Android (Pixel 8 emulator), macOS, and Web (Chrome); pure Flutter implementation supporting Windows and Linux.
- **Example App**: Standalone demonstration app in `example/` with an interactive "Glass Laboratory".
