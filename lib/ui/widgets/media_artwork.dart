import 'package:flutter/cupertino.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/media_item.dart';
import '../../state/app_state.dart';

/// Medya görselini ID üzerinden çözer ve ölçekli bir küçük resim çizer.
///
/// `AssetEntity` yalnızca görünür kart için çözümlenir; tüm galeri asla
/// belleğe alınmaz. Küçük resim boyutu sabit tutularak RAM korunur.
class MediaArtwork extends StatefulWidget {
  const MediaArtwork({
    super.key,
    required this.item,
    this.thumbnailSize = const ThumbnailSize(1080, 1920),
    this.fit = BoxFit.cover,
  });

  final MediaItem item;
  final ThumbnailSize thumbnailSize;
  final BoxFit fit;

  @override
  State<MediaArtwork> createState() => _MediaArtworkState();
}

class _MediaArtworkState extends State<MediaArtwork> {
  Future<AssetEntity?>? _entity;
  bool _originalFailed = false;

  @override
  void initState() {
    super.initState();
    _entity = _resolve();
  }

  @override
  void didUpdateWidget(covariant MediaArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id ||
        oldWidget.thumbnailSize != widget.thumbnailSize) {
      _entity = _resolve();
      _originalFailed = false;
    }
  }

  Future<AssetEntity?> _resolve() {
    return context.read<AppState>().media.entityOf(widget.item.id);
  }

  void _markOriginalFailed() {
    if (_originalFailed || !mounted) return;
    setState(() => _originalFailed = true);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AssetEntity?>(
      future: _entity,
      builder: (BuildContext context, AsyncSnapshot<AssetEntity?> snapshot) {
        final AssetEntity? entity = snapshot.data;
        if (entity == null) {
          return _ArtworkPlaceholder(
            loading: snapshot.connectionState == ConnectionState.waiting,
            isVideo: widget.item.isVideo,
          );
        }

        // 1. Hızlı yol: foto_manager küçük resmi (RAM dostu, ölçekli).
        return Image(
          image: AssetEntityImageProvider(
            entity,
            isOriginal: false,
            thumbnailSize: widget.thumbnailSize,
          ),
          fit: widget.fit,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          frameBuilder:
              (
                BuildContext context,
                Widget child,
                int? frame,
                bool wasSynchronouslyLoaded,
              ) {
                if (wasSynchronouslyLoaded) return child;
                return AnimatedOpacity(
                  opacity: frame == null ? 0 : 1,
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOut,
                  child: child,
                );
              },
          // 2. Yedek yol: küçük resim üretilemezse orijinal görseli çiz.
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stackTrace) {
                if (_originalFailed) {
                  return const _ArtworkPlaceholder(
                    loading: false,
                    isVideo: false,
                  );
                }
                return Image(
                  image: AssetEntityImageProvider(
                    entity,
                    isOriginal: true,
                    thumbnailSize: null,
                  ),
                  fit: widget.fit,
                  gaplessPlayback: true,
                  errorBuilder:
                      (
                        BuildContext context,
                        Object error,
                        StackTrace? stackTrace,
                      ) {
                        _markOriginalFailed();
                        return const _ArtworkPlaceholder(
                          loading: false,
                          isVideo: false,
                        );
                      },
                );
              },
        );
      },
    );
  }
}

class _ArtworkPlaceholder extends StatelessWidget {
  const _ArtworkPlaceholder({required this.loading, required this.isVideo});

  final bool loading;
  final bool isVideo;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF1C1C1E), Color(0xFF0A0A0F)],
        ),
      ),
      child: Center(
        child: loading
            ? const CupertinoActivityIndicator(radius: 11)
            : Icon(
                isVideo ? LucideIcons.play : LucideIcons.image,
                size: 26,
                color: AppColors.textTertiary,
              ),
      ),
    );
  }
}
