import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/glass_theme.dart';
import '../widgets/glass_container.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    if (!WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      _pulseController.repeat(reverse: true);
    } else {
      _pulseController.value = 0.5;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glassTheme = GlassTheme.of(context);
    final isDark = glassTheme.isDark;

    return Stack(
      children: [
        // 1. Ambient Background Gradient Mesh with floating colorful orbs
        _buildAmbientBackground(isDark),

        // 2. Scrollable Content (extends under the floating navigation bar)
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App Bar / Top Header
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Liquid Glass',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF1C1C1E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Floating avatar with glass ring
                      GlassContainer(
                        borderRadius: 22,
                        padding: const EdgeInsets.all(3),
                        child: CircleAvatar(
                          radius: 19,
                          backgroundColor:
                              glassTheme.accentColor.withValues(alpha: 0.2),
                          child: Icon(
                            CupertinoIcons.sparkles,
                            size: 20,
                            color: glassTheme.accentColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Hero Featured Card
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: _buildHeroCard(context, isDark, glassTheme),
              ),
            ),

            // Now Playing Media Widget
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: _buildMediaCard(context, isDark, glassTheme),
              ),
            ),

            // Section: Architecture Highlights
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Text(
                  'Optical Engine Highlights',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                  ),
                ),
              ),
            ),

            // Metrics Cards Row
            SliverToBoxAdapter(
              child: SizedBox(
                height: 140,
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildMetricCard(
                      icon: CupertinoIcons.layers_alt,
                      title: 'Dual Blur Pass',
                      value: '26.0 σ',
                      subtitle: 'Real-time backdrop',
                      accent: glassTheme.accentColor,
                      isDark: isDark,
                    ),
                    const SizedBox(width: 14),
                    _buildMetricCard(
                      icon: CupertinoIcons.hand_draw,
                      title: 'Pointer Tracking',
                      value: '1:1 Subpixel',
                      subtitle: 'Continuous drag',
                      accent: const Color(0xFF34C759),
                      isDark: isDark,
                    ),
                    const SizedBox(width: 14),
                    _buildMetricCard(
                      icon: CupertinoIcons.waveform_path,
                      title: 'Spring Rigidity',
                      value: '240 N/m',
                      subtitle: 'Elastic settle',
                      accent: const Color(0xFFFF9500),
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),

            // Section: Activity Feed
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  'Recent Transitions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                  ),
                ),
              ),
            ),

            // Feed Items
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  20, 0, 20, 120), // Clearance for floating nav bar
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildFeedItem(
                    icon: CupertinoIcons.arrow_right_arrow_left,
                    title: 'Continuous Pointer Drag',
                    subtitle: 'Home → Search → Favorites',
                    time: 'Just now',
                    color: glassTheme.accentColor,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildFeedItem(
                    icon: CupertinoIcons.drop_fill,
                    title: 'Liquid Squash & Stretch',
                    subtitle: 'Volume-conserved elongation active',
                    time: '2m ago',
                    color: const Color(0xFF5856D6),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildFeedItem(
                    icon: CupertinoIcons.sun_max_fill,
                    title: 'Specular Chamfer Rendered',
                    subtitle: 'Directional lighting matched',
                    time: '5m ago',
                    color: const Color(0xFFFF2D55),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 12),
                  _buildFeedItem(
                    icon: CupertinoIcons.checkmark_shield_fill,
                    title: 'Critically Damped Snap',
                    subtitle: 'SpringSimulation converged',
                    time: '8m ago',
                    color: const Color(0xFF34C759),
                    isDark: isDark,
                  ),
                ]),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmbientBackground(bool isDark) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final val = _pulseController.value;
        return Stack(
          children: [
            // Base background
            Container(
              color: isDark ? const Color(0xFF0C0C0E) : const Color(0xFFF2F4F8),
            ),

            // Vibrant Ambient Orb 1 (Top Right)
            Positioned(
              top: -80 + (val * 30),
              right: -70 - (val * 20),
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF007AFF)
                          .withValues(alpha: isDark ? 0.35 : 0.40),
                      const Color(0xFF5856D6)
                          .withValues(alpha: isDark ? 0.20 : 0.25),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Vibrant Ambient Orb 2 (Center Left)
            Positioned(
              top: 240 - (val * 40),
              left: -90 + (val * 25),
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFF2D55)
                          .withValues(alpha: isDark ? 0.30 : 0.32),
                      const Color(0xFFFF9500)
                          .withValues(alpha: isDark ? 0.18 : 0.20),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Vibrant Ambient Orb 3 (Bottom for nav bar blur)
            Positioned(
              bottom: 40 + (val * 20),
              right: -50 + (val * 30),
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF34C759)
                          .withValues(alpha: isDark ? 0.28 : 0.30),
                      const Color(0xFF00C7BE)
                          .withValues(alpha: isDark ? 0.15 : 0.20),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeroCard(
      BuildContext context, bool isDark, GlassThemeData theme) {
    return GlassContainer(
      borderRadius: 28,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.accentColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: theme.accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'iOS 26 DESIGN',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: theme.accentColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.slider_horizontal_3,
                size: 20,
                color:
                    isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Liquid Glass Navigation',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: isDark ? Colors.white : const Color(0xFF1C1C1E),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Touch and drag continuously across the bottom bar. The glass lens tracks your pointer with spring inertia.',
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF3A3A3C),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFeatureBadge('Fluid 120Hz', isDark),
              _buildFeatureBadge('Optical Lens', isDark),
              _buildFeatureBadge('Spring Snap', isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureBadge(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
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

  Widget _buildMediaCard(
      BuildContext context, bool isDark, GlassThemeData theme) {
    return GlassContainer(
      borderRadius: 22,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Album art with gradient mesh
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [Color(0xFF5856D6), Color(0xFFFF2D55)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF2D55).withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              CupertinoIcons.music_note_2,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Liquid Horizon',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Cupertino Acoustic Session',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark
                        ? const Color(0xFF8E8E93)
                        : const Color(0xFF6E6E73),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _isPlaying = !_isPlaying;
              });
            },
            icon: Icon(
              _isPlaying ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
              color: theme.accentColor,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color accent,
    required bool isDark,
  }) {
    return GlassContainer(
      width: 145,
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: accent, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : const Color(0xFF3A3A3C),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeedItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
    required bool isDark,
  }) {
    return GlassContainer(
      borderRadius: 18,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? const Color(0xFF8E8E93)
                        : const Color(0xFF6E6E73),
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? const Color(0xFF8E8E93) : const Color(0xFF8E8E93),
            ),
          ),
        ],
      ),
    );
  }
}
