import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';

import '../../app_state.dart';
import '../../models/pin_item.dart';
import '../../core/theme/pinwron_style.dart';

class PinDetailsScreen extends StatefulWidget {
  final PinItem pin;
  final PinwronAppState app;

  const PinDetailsScreen({super.key, required this.pin, required this.app});

  @override
  State<PinDetailsScreen> createState() => _PinDetailsScreenState();
}

class _PinDetailsScreenState extends State<PinDetailsScreen> {
  bool _saving = false;

  List<PinItem> get _relatedPins => catalogue
      .where(
        (item) =>
            item.category == widget.pin.category && item.id != widget.pin.id,
      )
      .take(12)
      .toList();

  Future<void> _downloadImage() async {
    if (_saving) return;
    setState(() => _saving = true);

    try {
      final bool hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final bool granted = await Gal.requestAccess();
        if (!granted) {
          throw Exception('Gallery permission was not granted.');
        }
      }

      if (widget.pin.path.startsWith('/')) {
        await Gal.putImage(widget.pin.path, album: 'PINWRON');
      } else {
        final ByteData data = await rootBundle.load(widget.pin.path);
        final Uint8List bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        await Gal.putImageBytes(bytes, album: 'PINWRON');
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image saved to your gallery.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save image: $error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMoreMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF211D2B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 18),
              ListTile(
                leading: const Icon(
                  Icons.download_rounded,
                  color: Colors.white,
                ),
                title: const Text(
                  'Download image',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: const Text(
                  'Save this Pin to your phone gallery',
                  style: TextStyle(color: Colors.white70),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _downloadImage();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.bookmark_border_rounded,
                  color: Colors.white,
                ),
                title: Text(
                  widget.app.saved.contains(widget.pin.id)
                      ? 'Remove from Saved'
                      : 'Save to PINWRON',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () {
                  widget.app.toggleSave(widget.pin.id);
                  setState(() {});
                  Navigator.pop(sheetContext);
                },
              ),
              if (widget.app.collections.isNotEmpty)
                ListTile(
                  leading: const Icon(
                    Icons.folder_copy_outlined,
                    color: Colors.white,
                  ),
                  title: const Text(
                    'Add to collection',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _chooseCollection();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _chooseCollection() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: StatefulBuilder(
          builder: (context, refresh) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(title: Text('Save to collection')),
              ...widget.app.collections.map((name) {
                final selected =
                    (widget.app.collectionPins[name] ?? const <String>[])
                        .contains(widget.pin.id);
                return CheckboxListTile(
                  value: selected,
                  title: Text(name),
                  onChanged: (_) {
                    widget.app.toggleCollectionPin(name, widget.pin.id);
                    refresh(() {});
                  },
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mainImage() {
    if (widget.pin.path.startsWith('/')) {
      return Image.file(
        File(widget.pin.path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _imageFallback(),
      );
    }
    return Image.asset(
      widget.pin.path,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => _imageFallback(),
    );
  }

  Widget _imageFallback() => Container(
    color: const Color(0xFF211D2B),
    alignment: Alignment.center,
    child: const Icon(
      Icons.image_not_supported_outlined,
      color: Colors.white70,
      size: 42,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final bool isSaved = widget.app.saved.contains(widget.pin.id);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: _mainImage()),

          // Top controls stay over the image, like the supplied reference.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _roundButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  _roundButton(
                    icon: Icons.more_horiz_rounded,
                    onTap: _showMoreMenu,
                  ),
                ],
              ),
            ),
          ),

          // Bottom actions remain visible while the related-Pins sheet is closed.
          Positioned(
            left: 18,
            right: 18,
            bottom: 22,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  _bottomAction(Icons.favorite_border_rounded, 'Like', () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Likes will be available with an account service.',
                        ),
                      ),
                    );
                  }),
                  const SizedBox(width: 20),
                  _bottomAction(Icons.mode_comment_outlined, 'Comment', () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Comments will be available in a future update.',
                        ),
                      ),
                    );
                  }),
                  const SizedBox(width: 20),
                  _bottomAction(Icons.share_outlined, 'Share', () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Share is not connected yet.'),
                      ),
                    );
                  }),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: brand,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () {
                      widget.app.toggleSave(widget.pin.id);
                      setState(() {});
                    },
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    label: Text(isSaved ? 'Saved' : 'Save'),
                  ),
                ],
              ),
            ),
          ),

          // Swipe upward to reveal related images. Dragging down closes the sheet.
          DraggableScrollableSheet(
            initialChildSize: 0.0,
            minChildSize: 0.0,
            maxChildSize: 0.72,
            snap: true,
            snapSizes: const [0.0, 0.42, 0.72],
            builder: (context, scrollController) {
              final related = _relatedPins;
              return Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF211D2B),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: CustomScrollView(
                  controller: scrollController,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          Container(
                            width: 48,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.pin.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                        ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${widget.pin.category}${widget.pin.creator == null ? '' : '  •  ${widget.pin.creator}'}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if ((widget.pin.description ?? '')
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      widget.pin.description!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'More like this',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (related.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'More Pins coming soon.',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _RelatedPinCard(
                              pin: related[index],
                              app: widget.app,
                            ),
                            childCount: related.length,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.78,
                              ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _roundButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: const Color(0x990A1025),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: Colors.white, size: 25),
        ),
      ),
    );
  }

  Widget _bottomAction(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 25),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _RelatedPinCard extends StatelessWidget {
  final PinItem pin;
  final PinwronAppState app;

  const _RelatedPinCard({required this.pin, required this.app});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PinDetailsScreen(pin: pin, app: app),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            pin.path.startsWith('/')
                ? Image.file(
                    File(pin.path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: Color(0xFF211D2B),
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  )
                : Image.asset(
                    pin.path,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: Color(0xFF211D2B),
                      child: Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
            Positioned(
              right: 7,
              top: 7,
              child: Material(
                color: Colors.white.withValues(alpha: 0.94),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => app.toggleSave(pin.id),
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: Icon(
                      app.saved.contains(pin.id)
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: brand,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
