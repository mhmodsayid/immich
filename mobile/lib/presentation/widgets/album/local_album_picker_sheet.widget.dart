import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/domain/models/album/local_album.model.dart';
import 'package:immich_mobile/extensions/build_context_extensions.dart';
import 'package:immich_mobile/generated/translations.g.dart';
import 'package:immich_mobile/pages/common/large_leading_tile.dart';
import 'package:immich_mobile/presentation/widgets/images/local_album_thumbnail.widget.dart';
import 'package:immich_mobile/providers/infrastructure/album.provider.dart';

Future<LocalAlbum?> pickLocalAlbum(BuildContext context, WidgetRef ref) async {
  final albums = await ref.read(localAlbumProvider.future);
  if (!context.mounted || albums.isEmpty) {
    return null;
  }

  if (albums.length == 1) {
    return albums.first;
  }

  return showModalBottomSheet<LocalAlbum>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _LocalAlbumPickerSheet(),
  );
}

class _LocalAlbumPickerSheet extends ConsumerWidget {
  const _LocalAlbumPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(localAlbumProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: albums.when(
          loading: () => const SizedBox(height: 160, child: Center(child: CircularProgressIndicator())),
          error: (error, _) => Padding(
            padding: const EdgeInsets.all(24),
            child: Text('$error', style: TextStyle(color: context.colorScheme.error)),
          ),
          data: (items) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Text(context.t.upload, style: context.textTheme.titleMedium),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.5),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final album = items[index];
                      return LargeLeadingTile(
                        leadingPadding: const EdgeInsets.only(right: 16),
                        leading: SizedBox(width: 56, height: 56, child: LocalAlbumThumbnail(albumId: album.id)),
                        title: Text(
                          album.name,
                          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(context.t.items_count(count: album.assetCount)),
                        onTap: () => Navigator.of(context).pop(album),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
