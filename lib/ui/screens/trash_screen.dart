import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/media_item.dart';
import '../../state/app_state.dart';
import '../widgets/fullscreen_preview.dart';
import '../widgets/glass.dart';
import '../widgets/media_artwork.dart';

/// SEKME 2 — Silme Kuyruğu.
class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key});

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  bool _deleting = false;
  String? _banner;
  bool _bannerIsError = false;
  Timer? _bannerTimer;

  @override
  void dispose() {
    _bannerTimer?.cancel();
    super.dispose();
  }

  void _showBanner(String text, {bool error = false}) {
    _bannerTimer?.cancel();
    setState(() {
      _banner = text;
      _bannerIsError = error;
    });
    _bannerTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() => _banner = null);
    });
  }

  Future<void> _confirmDelete(AppState state) async {
    if (state.trashCount == 0 || _deleting) return;
    Haptics.medium();

    final bool? confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text('Kalıcı olarak silinsin mi?'),
          content: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${state.trashCount} medya kalıcı olarak silinecek ve '
              '${Fmt.bytes(state.trashBytes)} alan açılacak. '
              'Android sistem onayı istenecek. Bu işlem geri alınamaz.',
              style: const TextStyle(fontSize: 13, height: 1.35),
            ),
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              isDefaultAction: true,
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgeç'),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    final DeleteReport report = await state.deleteTrash();
    if (!mounted) return;

    setState(() => _deleting = false);

    if (report.hasError) {
      _showBanner(report.error!, error: true);
      return;
    }
    if (report.deletedCount == 0) {
      _showBanner('Silme iptal edildi. Kuyruk olduğu gibi kaldı.');
      return;
    }

    final String tail = report.failedCount > 0
        ? ' · ${report.failedCount} öğe kuyrukta kaldı'
        : '';
    _showBanner(
      '${Fmt.bytes(report.freedBytes)} açıldı · '
      '${report.deletedCount} medya silindi$tail',
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final double navSpace = 94 + MediaQuery.viewPaddingOf(context).bottom;
    final List<TrashEntry> entries = state.trashItems;

    return SafeArea(
      bottom: false,
      child: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              _buildHeader(state),
              Expanded(
                child: entries.isEmpty
                    ? _EmptyTrash(navSpace: navSpace)
                    : CustomScrollView(
                        slivers: <Widget>[
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
                            sliver: SliverToBoxAdapter(
                              child: _StorageSummary(state: state),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                            sliver: SliverGrid.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 0.8,
                              ),
                              itemCount: entries.length,
                              itemBuilder: (BuildContext context, int index) {
                                final TrashEntry entry = entries[index];
                                return _TrashTile(
                                  key: ValueKey<String>(entry.id),
                                  entry: entry,
                                  onTap: () => showMediaPreview(
                                    context,
                                    entry.toMediaItem(),
                                  ),
                                  onRestore: () => context
                                      .read<AppState>()
                                      .restoreFromTrash(entry.id),
                                );
                              },
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: SizedBox(height: navSpace + 120),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          if (entries.isNotEmpty)
            Positioned(
              left: 20,
              right: 20,
              bottom: navSpace + 6,
              child: _buildActions(state),
            ),
          Positioned(
            top: 6,
            left: 20,
            right: 20,
            child: _BannerSlot(
              text: _banner,
              isError: _bannerIsError,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Silme Kuyruğu', style: AppText.largeTitle),
          const SizedBox(height: 6),
          Text(
            state.trashCount == 0
                ? 'Sola kaydırdığın her şey burada birikir.'
                : 'Henüz silinmedi. İstediğini kurtarabilirsin.',
            style: AppText.callout,
          ),
        ],
      ),
    );
  }

  Widget _buildActions(AppState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: double.infinity,
          child: CupertinoButton(
            onPressed: _deleting
                ? null
                : () async {
                    Haptics.light();
                    await context.read<AppState>().restoreAll();
                    if (!mounted) return;
                    _showBanner('Liste boşaltıldı. Tüm dosyalar güvende.');
                  },
            padding: const EdgeInsets.symmetric(vertical: 14),
            borderRadius: BorderRadius.circular(16),
            color: Colors.white.withValues(alpha: 0.08),
            child: const Text(
              'Tümünü Kurtar (Listeyi Boşalt)',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.35,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: CupertinoButton(
            onPressed: _deleting ? null : () => _confirmDelete(state),
            padding: const EdgeInsets.symmetric(vertical: 17),
            borderRadius: BorderRadius.circular(16),
            color: AppColors.red,
            disabledColor: AppColors.red.withValues(alpha: 0.5),
            child: _deleting
                ? const CupertinoActivityIndicator(
                    radius: 9,
                    color: AppColors.black,
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(
                        LucideIcons.trash2,
                        size: 16,
                        color: AppColors.black,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Hepsini Kalıcı Olarak Sil '
                        '(${Fmt.bytesCompact(state.trashBytes)} Aç)',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

/// Üst özet kartı — Apple "Depolama" widget'ı hissi.
class _StorageSummary extends StatelessWidget {
  const _StorageSummary({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: 26,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                LucideIcons.hardDrive,
                size: 13,
                color: AppColors.blue,
              ),
              const SizedBox(width: 7),
              Text(
                'AÇILMAYA HAZIR',
                style: AppText.caption.copyWith(
                  letterSpacing: 1.2,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              Fmt.bytes(state.trashBytes),
              key: ValueKey<int>(state.trashBytes),
              style: AppText.display.copyWith(fontSize: 42),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                '${Fmt.count(state.trashCount)} medya kuyrukta',
                style: AppText.callout.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (state.trashCount / 120).clamp(0.04, 1.0),
              minHeight: 5,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrashTile extends StatelessWidget {
  const _TrashTile({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onRestore,
  });

  final TrashEntry entry;
  final VoidCallback onTap;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const ColoredBox(color: AppColors.surface),
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: MediaArtwork(
              item: entry.toMediaItem(),
              thumbnailSize: const ThumbnailSize(420, 420),
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x66000000),
                    Color(0x00000000),
                    Color(0x99000000),
                  ],
                  stops: <double>[0, 0.45, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRestore,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.45),
                  border: Border.all(
                    color: AppColors.glassBorder,
                    width: 0.8,
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.undo2,
                  size: 12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          Positioned(
            left: 6,
            bottom: 6,
            child: Text(
              entry.isVideo
                  ? '${Fmt.duration(entry.duration)}  ·  ${Fmt.bytesCompact(entry.sizeBytes)}'
                  : Fmt.bytesCompact(entry.sizeBytes),
              style: AppText.caption.copyWith(
                fontSize: 9.5,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (entry.isVideo)
            const Positioned(
              right: 6,
              bottom: 7,
              child: Icon(
                LucideIcons.play,
                size: 9,
                color: AppColors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }
}

class _BannerSlot extends StatelessWidget {
  const _BannerSlot({required this.text, required this.isError});

  final String? text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedSlide(
        offset: text == null ? const Offset(0, -0.5) : Offset.zero,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: text == null ? 0 : 1,
          duration: const Duration(milliseconds: 200),
          child: GlassPanel(
            borderRadius: 18,
            blur: 26,
            tint: (isError ? AppColors.red : AppColors.green)
                .withValues(alpha: 0.18),
            borderColor: (isError ? AppColors.red : AppColors.green)
                .withValues(alpha: 0.4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                Icon(
                  isError ? LucideIcons.x : LucideIcons.check,
                  size: 15,
                  color: isError ? AppColors.red : AppColors.green,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    text ?? '',
                    style: AppText.footnote.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyTrash extends StatelessWidget {
  const _EmptyTrash({required this.navSpace});

  final double navSpace;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, navSpace),
        child: GlassPanel(
          borderRadius: 28,
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.red.withValues(alpha: 0.13),
                  border: Border.all(
                    color: AppColors.red.withValues(alpha: 0.32),
                    width: 0.9,
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.trash2,
                  size: 24,
                  color: AppColors.red,
                ),
              ),
              const SizedBox(height: 20),
              const Text('Kuyruk boş', style: AppText.title),
              const SizedBox(height: 8),
              Text(
                'Keşfet sekmesinde bir karta sola kaydırdığında '
                'buraya düşer. Kalıcı silme işlemi, bu ekrandaki '
                '“Hepsini Kalıcı Olarak Sil” butonuyla tek seferde yapılır.',
                textAlign: TextAlign.center,
                style: AppText.callout.copyWith(height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
