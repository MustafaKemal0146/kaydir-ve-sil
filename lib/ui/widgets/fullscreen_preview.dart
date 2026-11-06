import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/media_item.dart';
import '../../state/app_state.dart';
import '../widgets/glass.dart';
import '../widgets/media_artwork.dart';
import '../widgets/video_surface.dart';

/// Tam ekran, yakınlaştırılabilir medya önizlemesi.
Future<void> showMediaPreview(BuildContext context, MediaItem item) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Kapat',
    barrierColor: Colors.black.withValues(alpha: 0.94),
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      return _PreviewPage(item: item);
    },
    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final Animation<double> curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _PreviewPage extends StatelessWidget {
  const _PreviewPage({required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final AppState state = context.read<AppState>();
    final int? bytes = state.sizeFor(item.id);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              clipBehavior: Clip.none,
              child: Center(
                child: item.isVideo
                    ? AspectRatio(
                        aspectRatio: item.aspectRatio,
                        child: VideoSurface(
                          item: item,
                          muted: false,
                          autoplay: true,
                        ),
                      )
                    : MediaArtwork(
                        item: item,
                        fit: BoxFit.contain,
                        thumbnailSize: const ThumbnailSize(2048, 2048),
                      ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: GlassPill(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              item.isVideo
                                  ? LucideIcons.play
                                  : LucideIcons.image,
                              size: 11,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${Fmt.date(item.createdAt)}  ·  '
                                '${bytes == null ? Fmt.megapixels(item.width, item.height) : Fmt.bytes(bytes)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.footnote.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GlassIconButton(
                      icon: LucideIcons.x,
                      onTap: () => Navigator.of(context).maybePop(),
                      size: 38,
                      iconSize: 17,
                      tooltip: 'Kapat',
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Center(
                  child: GlassPill(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    child: Text(
                      item.isVideo
                          ? 'Video  ·  ${Fmt.duration(item.duration)}  ·  ${Fmt.resolution(item.width, item.height)}'
                          : 'Fotoğraf  ·  ${Fmt.resolution(item.width, item.height)}',
                      style: AppText.footnote.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
