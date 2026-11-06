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
/// Sağ üstte küçük EXIF çipi, video ise sol üstte ses düğmesi bulunur.
/// Kart içinde blur kullanılmaz; kaydırma sırasında GPU yükü azaltılır.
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

  static const Color _chipTint = Color(0x73000000);

  @override
  Widget build(BuildContext context) {
    final int? bytes = context.select<AppState, int?>(
      (AppState s) => s.sizeFor(item.id),
    );
    final bool muted = context.select<AppState, bool>(
      (AppState s) => s.videoMuted,
    );
    final bool autoplay = context.select<AppState, bool>(
      (AppState s) => s.autoplayVideos,
    );

    final double keepProgress = (horizontalPercent / 100)
        .clamp(0.0, 1.0)
        .toDouble();
    final double trashProgress = (-horizontalPercent / 100)
        .clamp(0.0, 1.0)
        .toDouble();

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              const ColoredBox(color: AppColors.surface),
              _buildMedia(muted, autoplay),
              const DecoratedBox(
                decoration: BoxDecoration(gradient: AppGradients.cardScrim),
              ),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (item.isVideo && isActive)
                      GlassIconButton(
                        icon: muted ? LucideIcons.volumeX : LucideIcons.volume2,
                        onTap: context.read<AppState>().toggleVideoMute,
                        tooltip: muted ? 'Sesi aç' : 'Sesi kapat',
                        size: 34,
                        iconSize: 15,
                        tint: _chipTint,
                        blur: 0,
                      ),
                    const Spacer(),
                    _buildInfoChip(bytes),
                  ],
                ),
              ),
              Positioned(left: 12, bottom: 12, child: _buildTypePill()),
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

  Widget _buildMedia(bool muted, bool autoplay) {
    if (!item.isVideo) {
      return MediaArtwork(item: item);
    }
    if (isActive) {
      return VideoSurface(
        item: item,
        muted: muted,
        autoplay: autoplay,
        progressInset: 48,
      );
    }
    return MediaArtwork(item: item);
  }

  Widget _buildInfoChip(int? bytes) {
    final String details = item.isVideo
        ? Fmt.duration(item.duration)
        : Fmt.resolution(item.width, item.height);

    return GlassPill(
      padding: const EdgeInsets.fromLTRB(9, 6, 10, 6),
      borderRadius: 12,
      tint: _chipTint,
      blur: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            bytes == null ? '— MB' : Fmt.bytesCompact(bytes),
            style: AppText.footnote.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            '${Fmt.date(item.createdAt)}  ·  $details',
            style: AppText.caption.copyWith(fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  Widget _buildTypePill() {
    return GlassPill(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      borderRadius: 11,
      tint: _chipTint,
      blur: 0,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            item.isVideo ? LucideIcons.play : LucideIcons.image,
            size: 10,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 5),
          Text(
            item.isVideo ? 'Video' : 'Fotoğraf',
            style: AppText.footnote.copyWith(
              fontSize: 10.5,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
