import 'dart:io';

import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/theme/pinwron_style.dart';
import '../../models/pin_item.dart';
import '../../core/widgets/pin_card.dart';

class SavedScreen extends StatefulWidget {
  final PinwronAppState app;
  const SavedScreen({super.key, required this.app});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  bool showCollections = false;

  @override
  Widget build(BuildContext context) {
    final pins = widget.app.allPins
        .where((pin) => widget.app.saved.contains(pin.id))
        .toList();
    final collections = widget.app.collections;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Saved',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  _roundAction(
                    Icons.create_new_folder_outlined,
                    _newCollection,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                '${pins.length} saved Pins  •  ${collections.length} collections',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _tab(
                      'Saved Pins',
                      !showCollections,
                      () => setState(() => showCollections = false),
                    ),
                    _tab(
                      'Collections',
                      showCollections,
                      () => setState(() => showCollections = true),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showCollections) ...[
            if (collections.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final name = collections[index];
                    final collectionItems = widget.app.pinsInCollection(name);
                    return _CollectionCard(
                      title: name,
                      pins: collectionItems,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _CollectionDetailScreen(
                            app: widget.app,
                            name: name,
                          ),
                        ),
                      ).then((_) => setState(() {})),
                      onLongPress: () => _collectionOptions(name),
                    );
                  }, childCount: collections.length),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: .92,
                  ),
                ),
              ),
          ] else ...[
            if (pins.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(
                  icon: Icons.bookmark_add_outlined,
                  title: 'Save what inspires you',
                  message:
                      'Tap the bookmark on any Pin and it will appear here.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, index) => PinCard(pin: pins[index], app: widget.app),
                    childCount: pins.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 12,
                    childAspectRatio: .68,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _roundAction(IconData icon, VoidCallback onTap) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(icon, color: brand, size: 21),
      ),
    ),
  );

  Widget _tab(String label, bool selected, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.surface
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .06),
                    blurRadius: 7,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? brand
                : Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    ),
  );

  void _newCollection() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create collection'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g. Travel inspiration',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isEmpty) return;
              if (widget.app.collections.contains(value)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'A collection with this name already exists.',
                    ),
                  ),
                );
                return;
              }
              widget.app.createCollection(value);
              setState(() => showCollections = true);
              Navigator.pop(dialogContext);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    ).then((_) => controller.dispose());
  }

  void _collectionOptions(String name) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListTile(
          leading: const Icon(Icons.delete_outline, color: Colors.red),
          title: const Text('Delete collection'),
          subtitle: const Text('Pins themselves will remain saved.'),
          onTap: () {
            widget.app.deleteCollection(name);
            setState(() {});
            Navigator.pop(sheetContext);
          },
        ),
      ),
    );
  }
}

class _CollectionDetailScreen extends StatefulWidget {
  final PinwronAppState app;
  final String name;
  const _CollectionDetailScreen({required this.app, required this.name});
  @override
  State<_CollectionDetailScreen> createState() =>
      _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<_CollectionDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final pins = widget.app.pinsInCollection(widget.name);
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: pins.isEmpty
          ? const _EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: 'This collection is empty',
              message:
                  'Open a Pin and use Add to collection to organize it here.',
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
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
    );
  }
}

class _CollectionCard extends StatelessWidget {
  final String title;
  final List<PinItem> pins;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  const _CollectionCard({
    required this.title,
    required this.pins,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final covers = pins.isEmpty
        ? catalogue.take(3).toList()
        : pins.take(3).toList();
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (covers.isEmpty)
                    Container(
                      color: const Color(0xFFEDE1FC),
                      child: const Icon(
                        Icons.folder_rounded,
                        size: 48,
                        color: brand,
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(child: _cover(covers[0])),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: _cover(
                                  covers.length > 1 ? covers[1] : covers[0],
                                ),
                              ),
                              const SizedBox(height: 3),
                              Expanded(
                                child: _cover(
                                  covers.length > 2 ? covers[2] : covers[0],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: .38),
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    right: 10,
                    bottom: 10,
                    child: Icon(
                      Icons.folder_special_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          Text(
            '${pins.length} Pins',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cover(PinItem pin) => SizedBox.expand(
    child: pin.path.startsWith('/')
        ? Image.file(
            File(pin.path),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Container(color: const Color(0xFFEDE1FC)),
          )
        : Image.asset(
            pin.path,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Container(color: const Color(0xFFEDE1FC)),
          ),
  );
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: const BoxDecoration(
              color: Color(0xFFF2ECFA),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 38, color: brand),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ],
      ),
    ),
  );
}
