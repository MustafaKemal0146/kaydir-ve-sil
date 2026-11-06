import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/media_item.dart';
import '../../state/app_state.dart';
import 'glass.dart';
import 'media_artwork.dart';
import 'video_surface.dart';

/// Destedeki tek bir medya kartı.
///
/// Kartın üstünde cam bilgi hapı, video ise ses düğmesi; kaydırma
/// yüzdesine göre opaklığı artan KALSIN / SİL damgaları bulunur.
class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.item,
    required this.horizontalPercent,
    required this.isActive,
  });

  final MediaItem item;

  /// -100 (tam sola) … +100 (tam sağa).
  final int horizontalPercent;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final int? bytes = state.sizeFor(item.id);

    final double keepProgress =
        (horizontalPercent / 100).clamp(0.0, 1.0).toDouble();
    final double trashProgress =
        (-horizontalPercent / 100).clamp(0.0, 1.0).toDouble();

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 34,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              const ColoredBox(color: AppColors.surface),
              _buildMedia(state),
              const DecoratedBox(
                decoration: BoxDecoration(gradient: AppGradients.cardScrim),
              ),
              Positioned(
                top: 14,
                left: 14,
                right: 14,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Flexible(child: _buildExifPill(context, bytes)),
                    const Spacer(),
                    if (item.isVideo && isActive)
                      GlassIconButton(
                        icon: state.videoMuted
                            ? LucideIcons.volumeX
                            : LucideIcons.volume2,
                        onTap: state.toggleVideoMute,
                        tooltip: state.videoMuted
                            ? 'Sesi aç'
                            : 'Sesi kapat',
                        size: 38,
                        iconSize: 17,
                      ),
                  ],
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: _buildBottomRow(bytes),
              ),
              SwipeStamp(
                label: 'KALSIN',
                color: AppColors.green,
                progress: keepProgress,
                alignment: const Alignment(-1, -0.34),
                angle: -0.2,
              ),
              SwipeStamp(
                label: 'SİL',
                color: AppColors.red,
                progress: trashProgress,
                alignment: const Alignment(1, -0.34),
                angle: 0.2,
              ),
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.glassBorder,
                      width: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMedia(AppState state) {
    if (!item.isVideo) {
      return MediaArtwork(item: item);
    }
    if (isActive) {
      return VideoSurface(
        item: item,
        muted: state.videoMuted,
        autoplay: state.autoplayVideos,
      );
    }
    return MediaArtwork(item: item);
  }

  Widget _buildExifPill(BuildContext context, int? bytes) {
    return GlassPill(
      padding: const EdgeInsets.fromLTRB(11, 8, 12, 9),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                item.isVideo ? LucideIcons.play : LucideIcons.image,
                size: 11,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                bytes == null ? '— MB' : Fmt.bytesCompact(bytes),
                style: AppText.headline.copyWith(fontSize: 13.5),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            Fmt.date(item.createdAt),
            style: AppText.footnote.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: 1),
          Text(
            item.isVideo
                ? '${Fmt.duration(item.duration)}  ·  ${Fmt.megapixels(item.width, item.height)}'
                : '${Fmt.megapixels(item.width, item.height)}  ·  ${Fmt.resolution(item.width, item.height)}',
            style: AppText.caption.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomRow(int? bytes) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        GlassPill(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          borderRadius: 12,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                item.isVideo ? LucideIcons.play : LucideIcons.images,
                size: 10,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                item.isVideo
                    ? 'Video  ·  ${Fmt.duration(item.duration)}'
                    : 'Fotoğraf',
                style: AppText.footnote.copyWith(
                  fontSize: 11,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        GlassPill(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          borderRadius: 12,
          child: Text(
            bytes == null
                ? Fmt.resolution(item.width, item.height)
                : Fmt.bytes(bytes),
            style: AppText.footnote.copyWith(
              fontSize: 11,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
