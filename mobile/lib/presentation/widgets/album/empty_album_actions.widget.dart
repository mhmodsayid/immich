import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/events.model.dart';
import 'package:immich_mobile/domain/utils/event_stream.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/providers/infrastructure/timeline.provider.dart';

class EmptyAlbumActions extends ConsumerStatefulWidget {
  const EmptyAlbumActions({super.key, required this.onSelectPhotos, required this.onUploadFromPhone});

  final VoidCallback onSelectPhotos;
  final VoidCallback onUploadFromPhone;

  @override
  ConsumerState<EmptyAlbumActions> createState() => _EmptyAlbumActionsState();
}

class _EmptyAlbumActionsState extends ConsumerState<EmptyAlbumActions> {
  StreamSubscription? _reloadSubscription;

  @override
  void initState() {
    super.initState();
    _reloadSubscription = EventStream.shared.listen<TimelineReloadEvent>((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    unawaited(_reloadSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalAssets = ref.watch(timelineServiceProvider.select((s) => s.totalAssets));
    if (totalAssets > 0) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t.add_photos.toUpperCase(),
                  style: context.textTheme.labelSmall?.copyWith(letterSpacing: 1.1, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                _EmptyAlbumActionButton(
                  icon: Icons.add_rounded,
                  label: context.t.select_photos,
                  onPressed: widget.onSelectPhotos,
                ),
                const SizedBox(height: 12),
                _EmptyAlbumActionButton(
                  icon: Icons.upload_rounded,
                  label: context.t.upload,
                  onPressed: widget.onUploadFromPhone,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyAlbumActionButton extends StatelessWidget {
  const _EmptyAlbumActionButton({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colorScheme.surfaceContainerHigh,
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: InkWell(
        onTap: onPressed,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Icon(icon, color: context.primaryColor),
              const SizedBox(width: 16),
              Text(
                label,
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: context.primaryColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
