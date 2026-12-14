import 'dart:io';

import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/theme/pinwron_style.dart';
import '../../core/widgets/pin_card.dart';
import '../../models/pin_item.dart';
import '../settings/settings_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final PinwronAppState app;
  const ProfileScreen({super.key, required this.app});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);

  PinwronAppState get app => widget.app;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  List<PinItem> get createdPins => app.created
      .map(
        (p) => PinItem(
          p['id'] as String,
          p['title'] as String,
          p['category'] as String,
          p['path'] as String,
          description: p['description'] as String?,
          creator: app.userName,
        ),
      )
      .toList();

  List<PinItem> get savedPins =>
      app.allPins.where((pin) => app.saved.contains(pin.id)).toList();

  Future<void> _editProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(app: app)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);


    return DefaultTabController(
      length: 3,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            automaticallyImplyLeading: false,
            expandedHeight: 190,
            toolbarHeight: 58,
            elevation: 0,
            scrolledUnderElevation: 1,
            backgroundColor: theme.scaffoldBackgroundColor,
            surfaceTintColor: Colors.transparent,
            title: const Text(
              'Profile',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            actions: [
              IconButton(
                tooltip: 'Settings',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SettingsScreen(app: app)),
                ),
                icon: const Icon(Icons.settings_outlined),
              ),
              const SizedBox(width: 6),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _cover(),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x55000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    bottom: 14,
                    child: Row(
                      children: [
                        _avatar(radius: 37, border: 3),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              app.userName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                shadows: [
                                  Shadow(blurRadius: 8, color: Colors.black54),
                                ],
                              ),
                            ),
                            Text(
                              app.userEmail.isEmpty
                                  ? '@${app.userName.toLowerCase().replaceAll(' ', '')}'
                                  : app.userEmail,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                shadows: [
                                  Shadow(blurRadius: 6, color: Colors.black54),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.userBio,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _editProfile,
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: const Text('Edit Profile'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: brand,
                            side: const BorderSide(color: brand),
                            minimumSize: const Size(0, 43),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _stat('${app.created.length}', 'Created'),
                      _stat('${app.saved.length}', 'Saved'),
                      _stat('${app.collections.length}', 'Collections'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _ProfileTabHeader(
              TabBar(
                controller: _tabs,
                indicatorColor: brand,
                indicatorWeight: 3,
                labelColor: brand,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
                tabs: const [
                  Tab(text: 'Created'),
                  Tab(text: 'Saved'),
                  Tab(text: 'Collections'),
                ],
              ),
              theme.scaffoldBackgroundColor,
            ),
          ),
          SliverToBoxAdapter(
            child: AnimatedBuilder(
              animation: _tabs,
              builder: (context, _) {
                final index = _tabs.index;
                if (index == 0) {
                  return _pinGrid(
                    createdPins,
                    'No Pins created yet',
                    'Your published Pins will appear here.',
                  );
                }
                if (index == 1) {
                  return _pinGrid(
                    savedPins,
                    'Nothing saved yet',
                    'Tap the bookmark on a Pin to save it here.',
                  );
                }
                return _collections();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _cover() {
    final path = app.coverPath;
    if (path != null && File(path).existsSync()) {
      return Image.file(File(path), fit: BoxFit.cover);
    }
    return Image.asset(
      'assets/images/onboarding/onboarding_2.jpg',
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF7B2FC4), Color(0xFF32105C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  Widget _avatar({double radius = 34, double border = 2}) {
    final path = app.avatarPath;
    return Container(
      padding: EdgeInsets.all(border),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFFEDE1FC),
        backgroundImage: path != null && File(path).existsSync()
            ? FileImage(File(path))
            : null,
        child: path == null || !File(path).existsSync()
            ? Icon(Icons.person, size: radius, color: brand)
            : null,
      ),
    );
  }

  Widget _stat(String value, String label) => Padding(
    padding: const EdgeInsets.only(left: 13),
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        Text(label, style: const TextStyle(fontSize: 10, color: muted)),
      ],
    ),
  );

  Widget _pinGrid(List<PinItem> pins, String title, String subtitle) {
    if (pins.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(28, 54, 28, 70),
        child: Column(
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 42,
              color: brand.withValues(alpha: .7),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 24),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: pins.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 12,
          childAspectRatio: .68,
        ),
        itemBuilder: (_, i) => PinCard(pin: pins[i], app: app),
      ),
    );
  }

  Widget _collections() {
    if (app.collections.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(28, 54, 28, 70),
        child: Column(
          children: [
            Icon(Icons.collections_bookmark_outlined, size: 42, color: brand),
            SizedBox(height: 12),
            Text(
              'No collections yet',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            SizedBox(height: 5),
            Text(
              'Create a collection in Saved to organize your Pins.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: app.collections.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.12,
        ),
        itemBuilder: (context, index) {
          final name = app.collections[index];
          final pins = app.pinsInCollection(name);
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (sheetContext) => SafeArea(
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * .72,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Text(
                              '${pins.length} Pins',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: pins.isEmpty
                            ? const Center(
                                child: Text('No Pins in this collection yet.'),
                              )
                            : GridView.builder(
                                padding: const EdgeInsets.all(12),
                                itemCount: pins.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 10,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: .68,
                                    ),
                                itemBuilder: (_, i) =>
                                    PinCard(pin: pins[i], app: app),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: .25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                      child: pins.isNotEmpty
                          ? _collectionImage(pins.first.path)
                          : const Center(
                              child: Icon(
                                Icons.collections_bookmark_outlined,
                                size: 38,
                                color: brand,
                              ),
                            ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Text(
                          '${pins.length}',
                          style: const TextStyle(color: muted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _collectionImage(String path) {
    if (path.startsWith('/') && File(path).existsSync()) {
      return Image.file(File(path), width: double.infinity, fit: BoxFit.cover);
    }
    return Image.asset(
      path,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: canvas,
        child: Center(child: Icon(Icons.image_outlined, color: brand)),
      ),
    );
  }
}

class _ProfileTabHeader extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color background;
  _ProfileTabHeader(this.tabBar, this.background);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;
  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => Material(
    color: background,
    elevation: overlapsContent ? 2 : 0,
    child: tabBar,
  );
  @override
  bool shouldRebuild(covariant _ProfileTabHeader oldDelegate) =>
      background != oldDelegate.background || tabBar != oldDelegate.tabBar;
}
