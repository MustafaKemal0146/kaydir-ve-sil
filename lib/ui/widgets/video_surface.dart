import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/media_item.dart';
import '../../data/services/media_service.dart';
import '../../state/app_state.dart';
import 'media_artwork.dart';

/// Aktif karttaki video.
///
/// Aynı anda bellekte yalnızca **bir** `VideoPlayerController` yaşar:
/// kart aktif değilken bu widget tamamen dispose edilir ve yerine küçük
/// resim gösterilir.
class VideoSurface extends StatefulWidget {
  const VideoSurface({
    super.key,
    required this.item,
    required this.muted,
    required this.autoplay,
    this.progressInset = 0,
  });

  final MediaItem item;
  final bool muted;
  final bool autoplay;

  /// İlerleme çubuğunun altından bırakılacak boşluk (kart etiketleri için).
  final double progressInset;

  @override
  State<VideoSurface> createState() => _VideoSurfaceState();
}

class _VideoSurfaceState extends State<VideoSurface> {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _playing = false;
  double _speed = 1;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void didUpdateWidget(covariant VideoSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _disposeController();
      _initialize();
      return;
    }
    if (oldWidget.muted != widget.muted) {
      _controller?.setVolume(widget.muted ? 0 : 1);
    }
  }

  Future<void> _initialize() async {
    final MediaService media = context.read<AppState>().media;
    try {
      final AssetEntity? entity = await media.entityOf(widget.item.id);
      if (!mounted) return;
      if (entity == null) {
        setState(() => _failed = true);
        return;
      }

      final VideoPlayerOptions options = VideoPlayerOptions(
        mixWithOthers: true,
      );
      final String? mediaUrl = await entity.getMediaUrl();
      if (!mounted) return;

      final VideoPlayerController controller;
      if (mediaUrl != null && mediaUrl.startsWith('content://')) {
        controller = VideoPlayerController.contentUri(
          Uri.parse(mediaUrl),
          videoPlayerOptions: options,
        );
      } else {
        final File? file = await entity.file;
        if (!mounted) return;
        if (file == null) {
          setState(() => _failed = true);
          return;
        }
        controller = VideoPlayerController.file(
          file,
          videoPlayerOptions: options,
        );
      }
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      await controller.setLooping(true);
      await controller.setVolume(widget.muted ? 0 : 1);
      if (widget.autoplay) {
        await controller.play();
      }

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _playing = widget.autoplay;
      });
    } catch (error) {
      debugPrint('Video hazırlanamadı: $error');
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _togglePlay() async {
    final VideoPlayerController? controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      await controller.pause();
      if (mounted) setState(() => _playing = false);
    } else {
      await controller.play();
      if (mounted) setState(() => _playing = true);
    }
  }

  Future<void> _setSpeed(double speed) async {
    final VideoPlayerController? controller = _controller;
    if (controller == null || _speed == speed) return;
    if (mounted) setState(() => _speed = speed);
    await controller.setPlaybackSpeed(speed);
  }

  void _resetSpeed() {
    if (_speed != 1) {
      _setSpeed(1);
    }
  }

  void _disposeController() {
    final VideoPlayerController? controller = _controller;
    _controller = null;
    controller?.dispose();
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VideoPlayerController? controller = _controller;

    if (controller == null || !controller.value.isInitialized) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          MediaArtwork(item: widget.item),
          if (_failed)
            const Center(
              child: Icon(
                LucideIcons.volumeX,
                size: 24,
                color: AppColors.textTertiary,
              ),
            ),
        ],
      );
    }

    final Size videoSize = controller.value.size;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: videoSize.width,
            height: videoSize.height,
            child: VideoPlayer(controller),
          ),
        ),
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _togglePlay,
            onLongPressStart: (_) => _setSpeed(2),
            onLongPressEnd: (_) => _resetSpeed(),
            onLongPressCancel: _resetSpeed,
          ),
        ),
        AnimatedOpacity(
          opacity: _playing ? 0 : 1,
          duration: const Duration(milliseconds: 160),
          child: IgnorePointer(
            child: Center(
              child: Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.42),
                  border: Border.all(color: AppColors.glassBorder, width: 0.8),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.play,
                  size: 24,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 52,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _speed > 1 ? 1 : 0,
              duration: const Duration(milliseconds: 140),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.glassBorder,
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    '${_speed.toStringAsFixed(0)}×',
                    style: AppText.footnote.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: widget.progressInset),
            child: ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: controller,
              builder:
                  (
                    BuildContext context,
                    VideoPlayerValue value,
                    Widget? child,
                  ) {
                    final int total = value.duration.inMilliseconds;
                    final double progress = total <= 0
                        ? 0
                        : (value.position.inMilliseconds / total).clamp(
                            0.0,
                            1.0,
                          );
                    return LinearProgressIndicator(
                      value: progress,
                      minHeight: 2.0,
                      backgroundColor: Colors.transparent,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.textPrimary,
                      ),
                    );
                  },
            ),
          ),
        ),
      ],
    );
  }
}
