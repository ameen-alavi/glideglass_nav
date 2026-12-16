import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/glass_theme.dart';
import '../widgets/glass_container.dart';

class ProfileScreen extends StatelessWidget {
  final GlassThemeData glassTheme;
  final ValueChanged<GlassThemeData> onThemeChanged;

  const ProfileScreen({
    super.key,
    required this.glassTheme,
    required this.onThemeChanged,
  });

  static const List<Map<String, dynamic>> _accentColors = [
    {'name': 'Apple Blue', 'color': Color(0xFF007AFF)},
    {'name': 'Neon Violet', 'color': Color(0xFF5856D6)},
    {'name': 'Emerald Glow', 'color': Color(0xFF34C759)},
    {'name': 'Sunset Coral', 'color': Color(0xFFFF2D55)},
    {'name': 'Warm Amber', 'color': Color(0xFFFF9500)},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = glassTheme.isDark;

    return Stack(
      children: [
        // Background
        Container(
          color: isDark ? const Color(0xFF0C0C0E) : const Color(0xFFF2F4F8),
        ),

        // Ambient Colored Background Glows
        Positioned(
          top: -40,
          left: -60,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: glassTheme.accentColor
                  .withValues(alpha: isDark ? 0.22 : 0.25),
            ),
          ),
        ),
        Positioned(
          bottom: 160,
          right: -70,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF5856D6)
                  .withValues(alpha: isDark ? 0.18 : 0.20),
            ),
          ),
        ),

        // Scrollable Content
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DESIGNER & LAB',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: isDark
                              ? const Color(0xFF8E8E93)
                              : const Color(0xFF6E6E73),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Profile & Lab',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color:
                              isDark ? Colors.white : const Color(0xFF1C1C1E),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Profile Card
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: _buildProfileCard(context, isDark),
              ),
            ),

            // Section: Interactive Glass Laboratory
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Liquid Glass Laboratory',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color:
                              isDark ? Colors.white : const Color(0xFF1C1C1E),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        onThemeChanged(const GlassThemeData());
                      },
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: glassTheme.accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Controls Card
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: _buildLabControlsCard(context, isDark),
              ),
            ),

            // Section: Architecture Specs
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  'Engine Specifications',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                  ),
                ),
              ),
            ),

            // Specs Card
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: SliverToBoxAdapter(
                child: _buildSpecsCard(context, isDark),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context, bool isDark) {
    return GlassContainer(
      borderRadius: 26,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Glowing Avatar
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  glassTheme.accentColor,
                  const Color(0xFF5856D6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: glassTheme.accentColor.withValues(alpha: 0.4),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                CupertinoIcons.person_fill,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'User',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      CupertinoIcons.checkmark_seal_fill,
                      color: glassTheme.accentColor,
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'UI/UX & Shader Engineer',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? const Color(0xFF8E8E93)
                        : const Color(0xFF6E6E73),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _buildStatPill('48 Designs', isDark),
                    _buildStatPill('60 FPS Fluid', isDark),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : const Color(0xFF3A3A3C),
        ),
      ),
    );
  }

  Widget _buildLabControlsCard(BuildContext context, bool isDark) {
    return GlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Dark Mode / Light Mode Switch
          Row(
            children: [
              Icon(
                isDark
                    ? CupertinoIcons.moon_stars_fill
                    : CupertinoIcons.sun_max_fill,
                size: 20,
                color: glassTheme.accentColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Dark Appearance',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CupertinoSwitch(
                value: isDark,
                activeTrackColor: glassTheme.accentColor,
                onChanged: (val) {
                  onThemeChanged(glassTheme.copyWith(isDark: val));
                },
              ),
            ],
          ),

          const Divider(height: 28),

          // 2. Blur Sigma Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Background Blur',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                ),
              ),
              Text(
                '${glassTheme.blurSigma.toStringAsFixed(0)} σ',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: glassTheme.accentColor,
                ),
              ),
            ],
          ),
          CupertinoSlider(
            value: glassTheme.blurSigma,
            min: 10.0,
            max: 45.0,
            activeColor: glassTheme.accentColor,
            onChanged: (val) {
              onThemeChanged(glassTheme.copyWith(blurSigma: val));
            },
          ),

          const SizedBox(height: 12),

          // 3. Dock Translucency Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dock Translucency',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                ),
              ),
              Text(
                '${(glassTheme.dockOpacity * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: glassTheme.accentColor,
                ),
              ),
            ],
          ),
          CupertinoSlider(
            value: glassTheme.dockOpacity,
            min: 0.35,
            max: 0.85,
            activeColor: glassTheme.accentColor,
            onChanged: (val) {
              onThemeChanged(glassTheme.copyWith(dockOpacity: val));
            },
          ),

          const SizedBox(height: 12),

          // 4. Liquid Elasticity (Squash & Stretch)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Liquid Elasticity',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                ),
              ),
              Text(
                '${glassTheme.elasticity.toStringAsFixed(1)}x',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: glassTheme.accentColor,
                ),
              ),
            ],
          ),
          CupertinoSlider(
            value: glassTheme.elasticity,
            min: 0.4,
            max: 1.8,
            activeColor: glassTheme.accentColor,
            onChanged: (val) {
              onThemeChanged(glassTheme.copyWith(elasticity: val));
            },
          ),

          const Divider(height: 28),

          // 5. Accent Color Selection Pills
          Text(
            'Liquid Glow Accent',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1C1C1E),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _accentColors.map((item) {
              final Color color = item['color'];
              final isSelected =
                  glassTheme.accentColor.toARGB32() == color.toARGB32();
              return GestureDetector(
                onTap: () {
                  onThemeChanged(glassTheme.copyWith(accentColor: color));
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: isSelected ? 0.5 : 0.2),
                        blurRadius: isSelected ? 12 : 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: isSelected
                      ? const Center(
                          child: Icon(
                            CupertinoIcons.checkmark,
                            color: Colors.white,
                            size: 18,
                          ),
                        )
                      : null,
                ),
              );
            }).toList(),
          ),

          const Divider(height: 28),

          // 6. Haptic Feedback Toggle
          Row(
            children: [
              Icon(
                CupertinoIcons.hand_point_right_fill,
                size: 18,
                color: glassTheme.accentColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Haptic Snapping Feedback',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CupertinoSwitch(
                value: glassTheme.enableHaptics,
                activeTrackColor: glassTheme.accentColor,
                onChanged: (val) {
                  onThemeChanged(glassTheme.copyWith(enableHaptics: val));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecsCard(BuildContext context, bool isDark) {
    return GlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSpecRow(
            label: 'Gesture Engine',
            detail: 'Listener with subpixel pointer tracking',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildSpecRow(
            label: 'Spring Physics',
            detail: 'Critically damped SpringSimulation (240 N/m)',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildSpecRow(
            label: 'Liquid Morphing',
            detail: 'Volume-conserving squash & stretch along velocity axis',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildSpecRow(
            label: 'Optical Material',
            detail: 'Dual-tier BackdropFilter with specular rim stroke',
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildSpecRow(
            label: 'Platform Architecture',
            detail: 'Pure Flutter & Dart • iOS Safe Area Insets',
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildSpecRow({
    required String label,
    required String detail,
    required bool isDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: glassTheme.accentColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            detail,
            style: TextStyle(
              fontSize: 12.5,
              color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF3A3A3C),
            ),
          ),
        ),
      ],
    );
  }
}
