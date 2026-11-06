import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../data/models/app_settings.dart';
import '../../data/services/media_service.dart';
import '../../state/app_state.dart';
import '../widgets/glass.dart';

/// Cupertino tarzı albüm seçici.
Future<void> showAlbumPicker(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (BuildContext context) => _AlbumSheet(state: state),
  );
}

class _AlbumSheet extends StatefulWidget {
  const _AlbumSheet({required this.state});

  final AppState state;

  @override
  State<_AlbumSheet> createState() => _AlbumSheetState();
}

class _AlbumSheetState extends State<_AlbumSheet> {
  late List<AssetPathEntity> _albums;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _albums = widget.state.albums;
    if (_albums.isEmpty) {
      _refresh();
    }
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final List<AssetPathEntity> paths =
        await widget.state.media.loadAlbums(type: widget.state.filter.requestType);
    if (!mounted) return;
    setState(() {
      _albums = paths;
      _loading = false;
    });
  }

  bool _isSelected(AssetPathEntity path) {
    final String? albumId = widget.state.albumId;
    if (albumId == null) return path.isAll;
    return path.id == albumId;
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.72;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: GlassPanel(
          borderRadius: 30,
          blur: 30,
          tint: const Color(0xF21C1C1E),
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 36,
                height: 4.5,
                margin: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  color: AppColors.textTertiary,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              GlassSheetHeader(
                title: 'Klasör Seç',
                subtitle: '${_albums.length} albüm bulundu',
                onClose: () => Navigator.of(context).maybePop(),
              ),
              const Divider(height: 0.8, thickness: 0.8, color: AppColors.separator),
              Flexible(
                child: _loading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: CupertinoActivityIndicator(radius: 12),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        shrinkWrap: true,
                        itemCount: _albums.length,
                        itemBuilder: (BuildContext context, int index) {
                          final AssetPathEntity path = _albums[index];
                          final bool selected = _isSelected(path);
                          return _AlbumRow(
                            path: path,
                            selected: selected,
                            service: widget.state.media,
                            onTap: () async {
                              Haptics.selection();
                              Navigator.of(context).maybePop();
                              await widget.state.setAlbum(
                                path.isAll ? null : path,
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlbumRow extends StatelessWidget {
  const _AlbumRow({
    required this.path,
    required this.selected,
    required this.service,
    required this.onTap,
  });

  final AssetPathEntity path;
  final bool selected;
  final MediaService service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white.withValues(alpha: 0.06),
                border: Border.all(
                  color: AppColors.glassBorder,
                  width: 0.8,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                path.isAll ? LucideIcons.images : LucideIcons.folder,
                size: 15,
                color: selected ? AppColors.blue : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    path.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body,
                  ),
                  const SizedBox(height: 2),
                  FutureBuilder<int>(
                    future: service.albumCount(path),
                    builder: (BuildContext context, AsyncSnapshot<int> snap) {
                      final int? count = snap.data;
                      return Text(
                        count == null ? '…' : '${Fmt.count(count)} öğe',
                        style: AppText.caption.copyWith(fontSize: 10.5),
                      );
                    },
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                LucideIcons.check,
                size: 17,
                color: AppColors.blue,
              ),
          ],
        ),
      ),
    );
  }
}
