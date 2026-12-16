import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/glass_theme.dart';
import '../widgets/glass_container.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedCategoryIndex = 0;

  final List<String> _categories = [
    'All',
    'Liquid Glass',
    'iOS 26',
    'Shaders',
    'visionOS',
    'Physics',
  ];

  final List<Map<String, dynamic>> _exploreItems = [
    {
      'title': 'Continuous Lens Track',
      'category': 'Physics',
      'likes': 1420,
      'gradient': [Color(0xFF007AFF), Color(0xFF00C7BE)],
      'icon': CupertinoIcons.hand_draw_fill,
      'height': 190.0,
    },
    {
      'title': 'Specular Bevel Rim',
      'category': 'Shaders',
      'likes': 982,
      'gradient': [Color(0xFF5856D6), Color(0xFFFF2D55)],
      'icon': CupertinoIcons.sparkles,
      'height': 230.0,
    },
    {
      'title': 'Liquid Droplet Morph',
      'category': 'Liquid Glass',
      'likes': 2105,
      'gradient': [Color(0xFFFF9500), Color(0xFFFF2D55)],
      'icon': CupertinoIcons.drop_fill,
      'height': 220.0,
    },
    {
      'title': 'Optical Dual-Pass Blur',
      'category': 'visionOS',
      'likes': 876,
      'gradient': [Color(0xFF34C759), Color(0xFF007AFF)],
      'icon': CupertinoIcons.layers_alt_fill,
      'height': 180.0,
    },
    {
      'title': 'Critically Damped Spring',
      'category': 'iOS 26',
      'likes': 1640,
      'gradient': [Color(0xFFAF52DE), Color(0xFF5856D6)],
      'icon': CupertinoIcons.waveform,
      'height': 210.0,
    },
    {
      'title': 'Ambient Drop Elevation',
      'category': 'Liquid Glass',
      'likes': 1130,
      'gradient': [Color(0xFFFF3B30), Color(0xFFFF9500)],
      'icon': CupertinoIcons.cube_box_fill,
      'height': 190.0,
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glassTheme = GlassTheme.of(context);
    final isDark = glassTheme.isDark;

    // Filter items based on selected category and search query
    final query = _searchController.text.toLowerCase();
    final filtered = _exploreItems.where((item) {
      final matchesCategory = _selectedCategoryIndex == 0 ||
          item['category'] == _categories[_selectedCategoryIndex];
      final matchesQuery = query.isEmpty ||
          item['title'].toString().toLowerCase().contains(query) ||
          item['category'].toString().toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return Stack(
      children: [
        // Background tint
        Container(
          color: isDark ? const Color(0xFF0C0C0E) : const Color(0xFFF2F4F8),
        ),

        // Ambient glow blobs
        Positioned(
          top: 100,
          left: -80,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF007AFF)
                  .withValues(alpha: isDark ? 0.20 : 0.25),
            ),
          ),
        ),
        Positioned(
          bottom: 120,
          right: -60,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFF2D55)
                  .withValues(alpha: isDark ? 0.20 : 0.22),
            ),
          ),
        ),

        // Main Scrollable Body
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Top App Bar
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EXPLORE & SEARCH',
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
                        'Discover',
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

            // Glass Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: GlassContainer(
                  borderRadius: 20,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        CupertinoIcons.search,
                        size: 20,
                        color: isDark
                            ? const Color(0xFF8E8E93)
                            : const Color(0xFF8E8E93),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          style: TextStyle(
                            fontSize: 15,
                            color:
                                isDark ? Colors.white : const Color(0xFF1C1C1E),
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search liquid glass effects, shaders...',
                            hintStyle: TextStyle(
                              fontSize: 14.5,
                              color: isDark
                                  ? const Color(0xFF636366)
                                  : const Color(0xFF8E8E93),
                            ),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          child: Icon(
                            CupertinoIcons.clear_circled_solid,
                            size: 18,
                            color: isDark
                                ? const Color(0xFF8E8E93)
                                : const Color(0xFF8E8E93),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Horizontal Categories Filter Chips
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = _selectedCategoryIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategoryIndex = index;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? glassTheme.accentColor
                              : (isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.black.withValues(alpha: 0.05)),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: glassTheme.accentColor
                                        .withValues(alpha: 0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          _categories[index],
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : (isDark
                                    ? Colors.white70
                                    : const Color(0xFF3A3A3C)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Masonry-style Grid of Cards
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.82,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = filtered[index];
                    return _buildExploreCard(item, isDark, glassTheme);
                  },
                  childCount: filtered.length,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExploreCard(
      Map<String, dynamic> item, bool isDark, GlassThemeData theme) {
    final List<Color> gradientColors = item['gradient'];
    return GlassContainer(
      borderRadius: 22,
      child: Stack(
        children: [
          // Background subtle gradient artwork
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  colors: [
                    gradientColors[0].withValues(alpha: isDark ? 0.35 : 0.40),
                    gradientColors[1].withValues(alpha: isDark ? 0.15 : 0.20),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // Content overlay
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Top row with category pill and like counter
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item['category'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          CupertinoIcons.heart_fill,
                          size: 12,
                          color: Color(0xFFFF2D55),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${item['likes']}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF3A3A3C),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Center Icon Graphic
                Center(
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: gradientColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: gradientColors[0].withValues(alpha: 0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      item['icon'],
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),

                // Bottom title
                Text(
                  item['title'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: isDark ? Colors.white : const Color(0xFF1C1C1E),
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
