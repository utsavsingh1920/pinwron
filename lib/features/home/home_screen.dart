import 'dart:io';

import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../models/pin_item.dart';
import '../../core/theme/pinwron_style.dart';
import '../pin_details/pin_details_screen.dart';
import '../notifications/notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  final PinwronAppState app;
  final ValueChanged<int> onTab;

  const HomeScreen({super.key, required this.app, required this.onTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String category = 'All';
  String feedMode = 'For You';

  final categories = const [
    'All',
    'Nature',
    'Travel',
    'Architecture',
    'Food',
    'Fashion',
    'Art & Illustration',
    'Photography',
    'Technology & Design',
  ];

  @override
  Widget build(BuildContext context) {
    final allItems = [
      ...widget.app.created.map(
        (p) => PinItem(
          p['id'],
          p['title'],
          p['category'],
          p['path'],
          description: p['description'] as String?,
          creator: widget.app.userName,
        ),
      ),
      ...catalogue,
    ];
    final filteredItems = allItems
        .where((p) => category == 'All' || p.category == category)
        .toList();
    final items = feedMode == 'Trending'
        ? filteredItems.reversed.toList()
        : filteredItems;

    return CustomScrollView(
      slivers: [
        // The brand header stays pinned; the categories scroll away.
        SliverAppBar(
          pinned: true,
          floating: false,
          elevation: 0,
          scrolledUnderElevation: 1,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: 66,
          automaticallyImplyLeading: false,
          titleSpacing: 18,
          title: Row(
            children: [
              Image.asset(
                'assets/images/logo/pinwron_logo_transparent.png',
                width: 38,
                height: 38,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 9),
              Text(
                'PINWRON',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .5,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NotificationsScreen()),
              ),
              icon: Icon(
                Icons.notifications_none_rounded,
                size: 27,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 17, left: 5),
              child: GestureDetector(
                onTap: () => widget.onTab(4),
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: const Color(0xFFEDE1FC),
                  backgroundImage: widget.app.avatarPath != null
                      ? FileImage(File(widget.app.avatarPath!))
                      : null,
                  child: widget.app.avatarPath == null
                      ? const Icon(Icons.person, color: brand, size: 21)
                      : null,
                ),
              ),
            ),
          ],
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
            child: Row(
              children: [
                for (final mode in const ['For You', 'Following', 'Trending'])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ChoiceChip(
                        label: Center(child: Text(mode)),
                        selected: feedMode == mode,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => feedMode = mode),
                        selectedColor: brand,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        side: BorderSide.none,
                        labelStyle: TextStyle(
                          color: feedMode == mode
                              ? Colors.white
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 3, 16, 8),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 9),
              itemBuilder: (context, index) {
                final value = categories[index];
                final selected = category == value;
                return ChoiceChip(
                  label: Text(value),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => category = value),
                  selectedColor: brand,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  labelStyle: TextStyle(
                    color: selected
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                );
              },
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 5, 12, 24),
            child: items.isEmpty
                ? const _EmptyFeed()
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _MasonryColumn(
                          app: widget.app,
                          items: [
                            for (var i = 0; i < items.length; i++)
                              if (i.isEven) _FeedEntry(items[i], i),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MasonryColumn(
                          app: widget.app,
                          items: [
                            for (var i = 0; i < items.length; i++)
                              if (i.isOdd) _FeedEntry(items[i], i),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _FeedEntry {
  final PinItem pin;
  final int index;
  const _FeedEntry(this.pin, this.index);
}

class _MasonryColumn extends StatelessWidget {
  final List<_FeedEntry> items;
  final PinwronAppState app;

  const _MasonryColumn({required this.items, required this.app});

  // A balanced mix of short and tall cards across both columns.
  static const heights = [
    235.0,
    275.0,
    205.0,
    260.0,
    245.0,
    215.0,
    280.0,
    225.0,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final entry in items) ...[
          _MasonryPinCard(
            pin: entry.pin,
            app: app,
            imageHeight: heights[entry.index % heights.length],
          ),
          const SizedBox(height: 15),
        ],
      ],
    );
  }
}

class _MasonryPinCard extends StatelessWidget {
  final PinItem pin;
  final PinwronAppState app;
  final double imageHeight;

  const _MasonryPinCard({
    required this.pin,
    required this.app,
    required this.imageHeight,
  });

  void _openDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PinDetailsScreen(pin: pin, app: app),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSaved = app.saved.contains(pin.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _openDetails(context),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: SizedBox(
              width: double.infinity,
              height: imageHeight,
              child: pin.path.startsWith('/')
                  ? Image.file(
                      File(pin.path),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _ImageFallback(),
                    )
                  : Image.asset(
                      pin.path,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const _ImageFallback(),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _openDetails(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pin.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      pin.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'More options',
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.more_horiz_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 23,
              ),
              onSelected: (value) {
                if (value == 'save') {
                  app.toggleSave(pin.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isSaved ? 'Pin removed from Saved' : 'Pin saved',
                      ),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                } else if (value == 'open') {
                  _openDetails(context);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'save',
                  child: Row(
                    children: [
                      Icon(
                        isSaved
                            ? Icons.bookmark_remove_outlined
                            : Icons.bookmark_add_outlined,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(isSaved ? 'Remove from Saved' : 'Save Pin'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'open',
                  child: Row(
                    children: [
                      Icon(Icons.open_in_new_rounded, size: 20),
                      SizedBox(width: 10),
                      Text('Open Pin'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) => Container(
    color: canvas,
    alignment: Alignment.center,
    child: const Icon(
      Icons.image_not_supported_outlined,
      color: brand,
      size: 30,
    ),
  );
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 90, horizontal: 24),
    child: Column(
      children: [
        Icon(Icons.photo_library_outlined, size: 52, color: brand),
        SizedBox(height: 12),
        Text(
          'No Pins in this category yet',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Try another category to discover more inspiration.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    ),
  );
}
