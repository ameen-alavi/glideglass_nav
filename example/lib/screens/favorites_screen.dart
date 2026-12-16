import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/glass_theme.dart';
import '../widgets/glass_container.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  int _selectedFilter = 0;
  final List<String> _filters = ['All', 'Glass Docks', 'Shaders', 'Surfaces'];

  final List<Map<String, dynamic>> _items = [
    {
      'id': 1,
      'title': 'Prismatic Liquid Dock',
      'category': 'Glass Docks',
      'tag': 'v2.4',
      'description': 'Continuous pointer tracking with 1:1 sub-pixel finger displacement.',
      'gradient': [Color(0xFF007AFF), Color(0xFF5856D6)],
      'icon': CupertinoIcons.layers_alt_fill,
      'isFavorite': true,
    },
    {
      'id': 2,
      'title': 'Convex Specular Lens',
      'category': 'Shaders',
      'tag': 'Optical',
      'description': 'Simulates 3D physical glass lens dome with ambient refraction bloom.',
      'gradient': [Color(0xFFFF2D55), Color(0xFFFF9500)],
      'icon': CupertinoIcons.sparkles,
      'isFavorite': true,
    },
    {
      'id': 3,
      'title': 'Chiseled Chamfer Rim',
      'category': 'Surfaces',
      'tag': 'Dual-Pass',
      'description': 'Directional lighting stroke imitating real optical glass edge highlights.',
      'gradient': [Color(0xFF34C759), Color(0xFF00C7BE)],
      'icon': CupertinoIcons.sun_max_fill,
      'isFavorite': true,
    },
    {
      'id': 4,
      'title': 'Critically Damped Spring',
      'category': 'Glass Docks',
      'tag': 'Physics',
      'description': 'SpringSimulation with zero bounce jitter and organic settle feel.',
      'gradient': [Color(0xFFAF52DE), Color(0xFF007AFF)],
      'icon': CupertinoIcons.waveform_path,
      'isFavorite': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final glassTheme = GlassTheme.of(context);
    final isDark = glassTheme.isDark;

    final filteredItems = _items.where((item) {
      if (_selectedFilter == 0) return true;
      return item['category'] == _filters[_selectedFilter];
    }).toList();

    return Stack(
      children: [
        // Background Tint
        Container(
          color: isDark ? const Color(0xFF0C0C0E) : const Color(0xFFF2F4F8),
        ),

        // Ambient Colored Glows
        Positioned(
          top: -60,
          right: -80,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF2D55).withValues(alpha: isDark ? 0.22 : 0.25),
            ),
          ),
        ),
        Positioned(
          bottom: 140,
          left: -70,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF5856D6).withValues(alpha: isDark ? 0.22 : 0.25),
            ),
          ),
        ),

        // Scrollable Content
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Top App Bar
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CURATED COLLECTION',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: isDark ? const Color(0xFF8E8E93) : const Color(0xFF6E6E73),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Favorites',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                                color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF2D55).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              CupertinoIcons.heart_fill,
                              size: 14,
                              color: Color(0xFFFF2D55),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${_items.where((i) => i['isFavorite'] == true).length} Saved',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFFF2D55),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Segmented Filter Pills
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = _selectedFilter == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedFilter = index;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? glassTheme.accentColor
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.05)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          _filters[index],
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : (isDark ? Colors.white70 : const Color(0xFF3A3A3C)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // List of Favorite Cards
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = filteredItems[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _buildFavoriteCard(item, isDark, glassTheme),
                    );
                  },
                  childCount: filteredItems.length,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFavoriteCard(Map<String, dynamic> item, bool isDark, GlassThemeData theme) {
    final List<Color> gradientColors = item['gradient'];
    final bool isFav = item['isFavorite'] == true;

    return GlassContainer(
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gradient Icon Capsule
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors[0].withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              item['icon'],
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item['title'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          item['isFavorite'] = !isFav;
                        });
                      },
                      child: Icon(
                        isFav ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
                        size: 20,
                        color: isFav ? const Color(0xFFFF2D55) : const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item['tag'],
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: theme.accentColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item['description'],
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: isDark ? const Color(0xFFD1D1D6) : const Color(0xFF636366),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
