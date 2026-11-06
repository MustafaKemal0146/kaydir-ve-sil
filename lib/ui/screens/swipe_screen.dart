import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/media_item.dart';
import '../../state/app_state.dart';
import '../widgets/glass.dart';
import '../widgets/media_card.dart';

/// SEKME 1 — Keşfet & Kaydır.
class SwipeScreen extends StatefulWidget {
  const SwipeScreen({super.key, required this.onOpenTrash});

  final VoidCallback onOpenTrash;

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen> {
  final CardSwiperController _swipeController = CardSwiperController();

  @override
  void dispose() {
    _swipeController.dispose();
    super.dispose();
  }

  void _swipeTo(CardSwiperDirection direction) {
    final AppState state = context.read<AppState>();
    if (!state.hasCards) return;
    Haptics.medium();
    _swipeController.swipe(direction);
  }

  void _undo() {
    final AppState state = context.read<AppState>();
    if (!state.canUndo) return;
    Haptics.selection();
    _swipeController.undo();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final double navSpace = 94 + MediaQuery.viewPaddingOf(context).bottom;

    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          _buildHeader(context, state),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 0),
              child: _buildDeck(context, state),
            ),
          ),
          _buildDock(context, state),
          SizedBox(height: navSpace),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const Expanded(
                child: Text('Kaydır ve Sil!', style: AppText.largeTitle),
              ),
              if (state.trashCount > 0)
                GlassPill(
                  onTap: widget.onOpenTrash,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  tint: AppColors.red.withValues(alpha: 0.16),
                  borderColor: AppColors.red.withValues(alpha: 0.34),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        LucideIcons.trash2,
                        size: 13,
                        color: AppColors.red,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${state.trashCount} Dosya',
                        style: AppText.footnote.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '  •  ',
                        style: AppText.footnote.copyWith(
                          color: AppColors.red.withValues(alpha: 0.7),
                          fontSize: 12,
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder: (
                          Widget child,
                          Animation<double> animation,
                        ) {
                          return FadeTransition(
                            opacity: animation,
                            child: SizeTransition(
                              sizeFactor: animation,
                              axis: Axis.horizontal,
                              child: child,
                            ),
                          );
                        },
                        child: Text(
                          Fmt.bytesCompact(state.trashBytes),
                          key: ValueKey<int>(state.trashBytes),
                          style: AppText.footnote.copyWith(
                            color: AppColors.red,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Flexible(
                child: GlassPill(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        LucideIcons.folder,
                        size: 11,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          state.albumName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.footnote.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '·',
                        style: AppText.footnote.copyWith(
                          color: AppColors.textTertiary,
                          fontSize: 11.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        state.filterSummary,
                        style: AppText.footnote.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${Fmt.count(state.cardCount)} kart',
                style: AppText.caption.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeck(BuildContext context, AppState state) {
    if (state.deckLoading) {
      return const Center(child: CupertinoActivityIndicator(radius: 13));
    }

    if (!state.hasCards) {
      return _EmptyDeck(
        albumName: state.albumName,
        hasSeenHistory: state.seenCount > 0,
        onRefresh: () => context.read<AppState>().rebuildDeck(),
        onResetSeen: () => context.read<AppState>().resetSeenHistory(),
      );
    }

    return CardSwiper(
      key: ValueKey<int>(state.deckGeneration),
      controller: _swipeController,
      cardsCount: state.deck.length,
      numberOfCardsDisplayed: math.min(3, state.deck.length),
      initialIndex: 0,
      isLoop: false,
      scale: 0.93,
      threshold: 38,
      maxAngle: 17,
      padding: EdgeInsets.zero,
      backCardOffset: const Offset(0, 12),
      duration: const Duration(milliseconds: 250),
      allowedSwipeDirection: const AllowedSwipeDirection.only(
        left: true,
        right: true,
      ),
      onSwipe: state.handleSwipe,
      onUndo: state.handleUndo,
      onEnd: state.handleDeckEnd,
      cardBuilder: (
        BuildContext context,
        int index,
        int horizontalPercent,
        int verticalPercent,
      ) {
        if (index >= state.deck.length) {
          return const SizedBox.shrink();
        }
        final MediaItem item = state.deck[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 3),
          child: MediaCard(
            item: item,
            horizontalPercent: horizontalPercent,
            isActive: index == state.currentIndex,
          ),
        );
      },
    );
  }

  Widget _buildDock(BuildContext context, AppState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 18, 26, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          _DockButton(
            icon: LucideIcons.trash2,
            color: AppColors.red,
            size: 64,
            label: 'Sil',
            onTap: state.hasCards
                ? () => _swipeTo(CardSwiperDirection.left)
                : null,
          ),
          _DockButton(
            icon: LucideIcons.undo2,
            color: AppColors.yellow,
            size: 52,
            label: 'Geri Al',
            filled: false,
            onTap: state.canUndo ? _undo : null,
          ),
          _DockButton(
            icon: LucideIcons.heart,
            color: AppColors.green,
            size: 64,
            label: 'Kalsın',
            onTap: state.hasCards
                ? () => _swipeTo(CardSwiperDirection.right)
                : null,
          ),
        ],
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.icon,
    required this.color,
    required this.size,
    required this.onTap,
    required this.label,
    this.filled = true,
  });

  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback? onTap;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          button: true,
          enabled: enabled,
          label: label,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: AnimatedOpacity(
              opacity: enabled ? 1 : 0.35,
              duration: const Duration(milliseconds: 180),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: color.withValues(alpha: enabled ? 0.26 : 0.08),
                      blurRadius: 28,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withValues(alpha: filled ? 0.2 : 0.1),
                        border: Border.all(
                          color: color.withValues(alpha: 0.42),
                          width: 0.9,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        icon,
                        size: size * 0.36,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppText.caption.copyWith(
            fontSize: 10.5,
            letterSpacing: -0.1,
            color: enabled
                ? AppColors.textSecondary
                : AppColors.textTertiary.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

class _EmptyDeck extends StatelessWidget {
  const _EmptyDeck({
    required this.albumName,
    required this.hasSeenHistory,
    required this.onRefresh,
    required this.onResetSeen,
  });

  final String albumName;
  final bool hasSeenHistory;
  final VoidCallback onRefresh;
  final VoidCallback onResetSeen;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassPanel(
        borderRadius: 28,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.blue.withValues(alpha: 0.14),
                border: Border.all(
                  color: AppColors.blue.withValues(alpha: 0.35),
                  width: 0.9,
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.sparkles,
                size: 26,
                color: AppColors.blue,
              ),
            ),
            const SizedBox(height: 20),
            const Text('Deste bitti', style: AppText.title),
            const SizedBox(height: 8),
            Text(
              hasSeenHistory
                  ? '“$albumName” içindeki tüm medyaları inceledin. '
                      'İncelenen geçmişini sıfırlarsan tekrar karşına çıkarlar.'
                  : '“$albumName” içinde incelenecek yeni medya kalmadı. '
                      'Filtreyi değiştirip yenileyebilirsin.',
              textAlign: TextAlign.center,
              style: AppText.callout.copyWith(height: 1.45),
            ),
            const SizedBox(height: 22),
            Row(
              children: <Widget>[
                if (hasSeenHistory)
                  Expanded(
                    child: CupertinoButton(
                      onPressed: onResetSeen,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      borderRadius: BorderRadius.circular(16),
                      color: Colors.white.withValues(alpha: 0.08),
                      child: const Text(
                        'Geçmişi Sıfırla',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                if (hasSeenHistory) const SizedBox(width: 10),
                Expanded(
                  child: CupertinoButton(
                    onPressed: onRefresh,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    borderRadius: BorderRadius.circular(16),
                    color: AppColors.blue,
                    child: const Text(
                      'Yenile',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
