import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import 'glass.dart';

/// Havada asılı, kapsül formunda buzlu cam alt gezinme çubuğu.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.index,
    required this.onChanged,
    this.trashCount = 0,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final int trashCount;

  static const List<_NavItem> _items = <_NavItem>[
    _NavItem(
      icon: LucideIcons.layers,
      label: 'Keşfet',
      accent: AppColors.blue,
    ),
    _NavItem(
      icon: LucideIcons.trash2,
      label: 'Kuyruk',
      accent: AppColors.red,
    ),
    _NavItem(
      icon: LucideIcons.settings,
      label: 'Ayarlar',
      accent: AppColors.textPrimary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      borderRadius: 36,
      blur: 28,
      tint: Colors.white.withValues(alpha: 0.07),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.5),
          blurRadius: 32,
          offset: const Offset(0, 14),
        ),
      ],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          for (int i = 0; i < _items.length; i++)
            Expanded(
              child: _NavButton(
                item: _items[i],
                selected: i == index,
                badge: i == 1 ? trashCount : 0,
                onTap: () {
                  if (i == index) return;
                  Haptics.selection();
                  onChanged(i);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final Color color =
        selected ? item.accent : AppColors.textSecondary.withValues(alpha: 0.75);

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: selected
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.transparent,
            border: Border.all(
              color: selected ? AppColors.glassBorder : Colors.transparent,
              width: 0.8,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Icon(item.icon, size: 20, color: color),
                  if (badge > 0)
                    Positioned(
                      top: -4,
                      right: -7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        constraints: const BoxConstraints(minWidth: 14),
                        decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          badge > 99 ? '99+' : '$badge',
                          style: AppText.caption.copyWith(
                            fontSize: 9,
                            color: AppColors.black,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                item.label,
                style: AppText.caption.copyWith(
                  fontSize: 10,
                  letterSpacing: -0.1,
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
