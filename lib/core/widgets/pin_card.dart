import 'dart:io';

import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../models/pin_item.dart';
import '../../core/theme/pinwron_style.dart';
import '../../features/pin_details/pin_details_screen.dart';

/// Reusable pin card shared by Explore, Search, Saved and Profile.
class PinCard extends StatelessWidget {
  final PinItem pin;
  final PinwronAppState app;

  const PinCard({super.key, required this.pin, required this.app});

  @override
  Widget build(BuildContext context) {
    final isSaved = app.saved.contains(pin.id);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PinDetailsScreen(pin: pin, app: app),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: pin.path.startsWith('/')
                      ? Image.file(
                          File(pin.path),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _PinImageFallback(),
                        )
                      : Image.asset(
                          pin.path,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const _PinImageFallback(),
                        ),
                ),
                Positioned(
                  top: 7,
                  right: 7,
                  child: Material(
                    color: Theme.of(context).colorScheme.surface
                        .withValues(alpha: 0.96),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        app.toggleSave(pin.id);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: brand,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pin.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          Text(
            pin.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _PinImageFallback extends StatelessWidget {
  const _PinImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: canvas,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: brand,
        size: 30,
      ),
    );
  }
}
