import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../models/pin_item.dart';
import '../../core/theme/pinwron_style.dart';
import '../../core/widgets/pin_card.dart';
import '../search/search_screen.dart';

class ExploreScreen extends StatefulWidget {
  final PinwronAppState app;
  const ExploreScreen({super.key, required this.app});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String activeChip = 'Trending';
  String? selectedCategory;

  static const List<String> categories = [
    'Nature',
    'Fashion',
    'Architecture',
    'Art & Illustration',
    'Travel',
    'Food',
    'Photography',
    'Technology & Design',
  ];

  static const Map<String, IconData> categoryIcons = {
    'Nature': Icons.eco_outlined,
    'Fashion': Icons.person_outline_rounded,
    'Architecture': Icons.apartment_rounded,
    'Art & Illustration': Icons.palette_outlined,
    'Travel': Icons.flight_takeoff_rounded,
    'Food': Icons.restaurant_outlined,
    'Photography': Icons.camera_alt_outlined,
    'Technology & Design': Icons.layers_outlined,
  };

  List<String> get visibleCategories {
    switch (activeChip) {
      case 'Wallpapers':
        return ['Nature', 'Travel', 'Art & Illustration', 'Photography'];
      case 'Design':
        return ['Architecture', 'Art & Illustration', 'Technology & Design'];
      case 'Photography':
        return ['Photography', 'Nature', 'Travel', 'Fashion'];
      default:
        return categories;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (selectedCategory != null) {
      final pins = widget.app.allPins
          .where((pin) => pin.category == selectedCategory)
          .toList();
      return SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 18, 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() => selectedCategory = null),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(
                    child: Text(
                      selectedCategory!,
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    '${pins.length} Pins',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
                itemCount: pins.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12,
                  childAspectRatio: .68,
                ),
                itemBuilder: (_, index) =>
                    PinCard(pin: pins[index], app: widget.app),
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Explore',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SearchScreen(app: widget.app),
                  ),
                ),
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0D241044),
                        blurRadius: 12,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 24,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Search ideas, creators, tags...',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.tune_rounded,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 22,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 62,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 5),
                children: [
                  _exploreChip('Trending', Icons.trending_up_rounded),
                  _exploreChip('Wallpapers', Icons.image_outlined),
                  _exploreChip('Design', Icons.layers_outlined),
                  _exploreChip('Photography', Icons.camera_alt_outlined),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate((context, index) {
                final category =
                    visibleCategories[index % visibleCategories.length];
                final categoryPins = catalogue
                    .where((pin) => pin.category == category)
                    .toList();
                if (categoryPins.isEmpty) {
                  return const SizedBox.shrink();
                }
                return _ExploreCategoryCard(
                  title: category,
                  pinCount: categoryPins.length,
                  imagePath: categoryPins.first.path,
                  icon: categoryIcons[category] ?? Icons.grid_view_rounded,
                  onTap: () => setState(() => selectedCategory = category),
                );
              }, childCount: visibleCategories.length * 2),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _exploreChip(String label, IconData icon) {
    final selected = activeChip == label;
    return Padding(
      padding: const EdgeInsets.only(right: 9),
      child: ChoiceChip(
        avatar: Icon(icon, size: 18, color: selected ? Colors.white : brand),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => activeChip = label),
        selectedColor: brand,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        side: BorderSide(color: selected ? brand : line),
        labelStyle: TextStyle(
          color: selected
              ? Colors.white
              : Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    );
  }
}

class _ExploreCategoryCard extends StatelessWidget {
  final String title;
  final int pinCount;
  final String imagePath;
  final IconData icon;
  final VoidCallback onTap;

  const _ExploreCategoryCard({
    required this.title,
    required this.pinCount,
    required this.imagePath,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: const Color(0xFFEDE1FC),
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: brand,
                    size: 32,
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0x16000000),
                    Color(0xD9000000),
                  ],
                  stops: [0.35, 0.62, 1],
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 8,
              bottom: 11,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(icon, color: Colors.white, size: 25),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$pinCount Pins',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
