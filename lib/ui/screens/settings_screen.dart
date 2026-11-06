import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/app_settings.dart';
import '../../state/app_state.dart';
import '../widgets/album_picker.dart';
import '../widgets/glass.dart';

/// SEKME 3 — Ayarlar ve Akıllı Filtreler (iOS "Ayarlar" görünümü).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final double navSpace = 94 + MediaQuery.viewPaddingOf(context).bottom;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, navSpace + 24),
        children: <Widget>[
          const Text('Ayarlar', style: AppText.largeTitle),
          const SizedBox(height: 6),
          Text(
            'Kaydır ve Sil! deneyimini kendine göre ayarla.',
            style: AppText.callout,
          ),
          const SizedBox(height: 22),
          _Section(
            title: 'ÖMÜR BOYU',
            children: <Widget>[
              _LifetimeStatsCard(state: state),
            ],
          ),
          _Section(
            title: 'MEDYA',
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                child: CupertinoSlidingSegmentedControl<int>(
                  groupValue: state.filter.index,
                  backgroundColor: Colors.white.withValues(alpha: 0.06),
                  thumbColor: AppColors.surfaceElevated,
                  padding: const EdgeInsets.all(3),
                  children: <int, Widget>{
                    for (final MediaFilterType type in MediaFilterType.values)
                      type.index: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          type.label,
                          style: AppText.footnote.copyWith(
                            fontSize: 12.5,
                            color: state.filter == type
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: state.filter == type
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                  },
                  onValueChanged: (int? value) {
                    if (value == null) return;
                    Haptics.selection();
                    context
                        .read<AppState>()
                        .setFilter(MediaFilterType.values[value]);
                  },
                ),
              ),
              const _Divider(),
              _SettingTile(
                leading: LucideIcons.folder,
                leadingColor: AppColors.blue,
                title: 'Klasör / Albüm',
                subtitle: state.albumName,
                trailing: const Icon(
                  LucideIcons.chevronRight,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
                onTap: () => showAlbumPicker(context, state),
              ),
            ],
          ),
          _Section(
            title: 'GETİRME VE SIRALAMA',
            children: <Widget>[
              for (int i = 0; i < SortStrategy.values.length; i++) ...<Widget>[
                if (i > 0) const _Divider(),
                _SettingTile(
                  leading: _sortIcon(SortStrategy.values[i]),
                  leadingColor: AppColors.textSecondary,
                  title: SortStrategy.values[i].label,
                  subtitle: SortStrategy.values[i].description,
                  trailing: state.sort == SortStrategy.values[i]
                      ? const Icon(
                          LucideIcons.check,
                          size: 17,
                          color: AppColors.blue,
                        )
                      : null,
                  onTap: () {
                    Haptics.selection();
                    context.read<AppState>().setSort(SortStrategy.values[i]);
                  },
                ),
              ],
            ],
          ),
          _Section(
            title: 'DENEYİM',
            children: <Widget>[
              _SwitchTile(
                title: 'Videoları Otomatik Oynat',
                subtitle: 'Kart öne geldiğinde video sessizce başlar.',
                value: state.autoplayVideos,
                onChanged: (bool value) {
                  Haptics.selection();
                  context.read<AppState>().setAutoplayVideos(value);
                },
              ),
              const _Divider(),
              _SwitchTile(
                title: 'Videoları Sessiz Başlat',
                subtitle: 'Sesi kart üzerindeki düğmeyle açabilirsin.',
                value: state.muteVideos,
                onChanged: (bool value) {
                  Haptics.selection();
                  context.read<AppState>().setMuteVideos(value);
                },
              ),
              const _Divider(),
              _SwitchTile(
                title: 'Dokunsal Titreşim',
                subtitle: 'Kaydırma, geri alma ve silmede hafif titreşim.',
                value: state.hapticsEnabled,
                onChanged: (bool value) {
                  context.read<AppState>().setHapticsEnabled(value);
                },
              ),
            ],
          ),
          _Section(
            title: 'VERİ YÖNETİMİ',
            children: <Widget>[
              _SettingTile(
                leading: LucideIcons.undo2,
                leadingColor: AppColors.yellow,
                title: 'İncelenen Medya Geçmişini Sıfırla',
                subtitle:
                    '${Fmt.count(state.seenCount)} medya “kalsın” olarak işaretli.',
                isDestructive: false,
                onTap: () => _confirmResetSeen(context, state),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Center(
            child: Column(
              children: <Widget>[
                Text(
                  'Kaydır ve Sil!  ·  1.0.0',
                  style: AppText.caption.copyWith(fontSize: 10.5),
                ),
                const SizedBox(height: 5),
                Text(
                  'Hiçbir medya yüklenmez. Tüm veriler cihazında kalır.',
                  textAlign: TextAlign.center,
                  style: AppText.caption.copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static IconData _sortIcon(SortStrategy strategy) {
    switch (strategy) {
      case SortStrategy.shuffle:
        return LucideIcons.shuffle;
      case SortStrategy.largest:
        return LucideIcons.hardDrive;
      case SortStrategy.oldest:
        return LucideIcons.clock;
      case SortStrategy.newest:
        return LucideIcons.sparkles;
    }
  }

  Future<void> _confirmResetSeen(BuildContext context, AppState state) async {
    if (state.seenCount == 0) {
      Haptics.light();
      return;
    }

    final bool? confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (BuildContext context) => CupertinoAlertDialog(
        title: const Text('Geçmiş sıfırlansın mı?'),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Daha önce “kalsın” dediğin ${Fmt.count(state.seenCount)} medya '
            'tekrar inceleme havuzuna dahil olur. Dosyalarına dokunulmaz.',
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
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    Haptics.medium();
    await state.resetSeenHistory();
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(left: 14, bottom: 8),
            child: Text(
              title,
              style: AppText.caption.copyWith(
                letterSpacing: 1.1,
                fontSize: 10,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          GlassPanel(
            borderRadius: 20,
            blur: 20,
            tint: const Color(0x0FFFFFFF),
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 54),
      child: Divider(
        height: 0.8,
        thickness: 0.8,
        color: AppColors.separator,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.title,
    required this.leading,
    required this.leadingColor,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.isDestructive = false,
  });

  final String title;
  final String? subtitle;
  final IconData leading;
  final Color leadingColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                color: leadingColor.withValues(alpha: 0.16),
              ),
              alignment: Alignment.center,
              child: Icon(leading, size: 13, color: leadingColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: AppText.body.copyWith(
                      fontSize: 14,
                      color: isDestructive ? AppColors.red : AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppText.caption.copyWith(
                        fontSize: 10.5,
                        letterSpacing: -0.1,
                        height: 1.3,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 10),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  style: AppText.body.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppText.caption.copyWith(
                    fontSize: 10.5,
                    height: 1.3,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CupertinoSwitch(
            value: value,
            activeTrackColor: AppColors.green,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _LifetimeStatsCard extends StatelessWidget {
  const _LifetimeStatsCard({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                LucideIcons.sparkles,
                size: 13,
                color: AppColors.green,
              ),
              const SizedBox(width: 7),
              Text(
                'TOPLAM KAZANÇ',
                style: AppText.caption.copyWith(
                  letterSpacing: 1.1,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      Fmt.bytes(state.stats.freedBytes),
                      style: AppText.metric,
                    ),
                    const SizedBox(height: 4),
                    Text('Açılan Alan', style: AppText.caption),
                  ],
                ),
              ),
              Container(
                width: 0.8,
                height: 42,
                color: AppColors.separator,
              ),
              const SizedBox(width: 18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    Fmt.count(state.stats.deletedCount),
                    style: AppText.metric,
                  ),
                  const SizedBox(height: 4),
                  Text('Silinen Medya', style: AppText.caption),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
