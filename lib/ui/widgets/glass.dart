import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// visionOS tarzı buzlu cam panel.
///
/// [BackdropFilter] + yarı saydam dolgu + 0.8px parlak kenarlık.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = 28,
    this.blur = 24,
    this.tint = AppColors.glassFill,
    this.borderColor = AppColors.glassBorder,
    this.gradient,
    this.boxShadow,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color tint;
  final Color borderColor;
  final Gradient? gradient;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(borderRadius);

    final Widget body = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: gradient == null ? tint : null,
        gradient: gradient,
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Padding(padding: padding, child: child),
    );

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: boxShadow),
      child: ClipRRect(
        borderRadius: radius,
        child: blur <= 0
            ? body
            : BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: body,
              ),
      ),
    );
  }
}

/// Cam üzerinde küçük, yuvarlak ikon butonu (kart üzeri kontroller).
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 40,
    this.iconSize = 18,
    this.color = AppColors.textPrimary,
    this.tint = AppColors.glassFill,
    this.tooltip,
    this.blur = 18,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color color;
  final Color tint;
  final String? tooltip;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final Widget disc = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tint,
        border: Border.all(color: AppColors.glassBorder, width: 0.8),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: iconSize, color: color),
    );

    final Widget button = Semantics(
      button: true,
      label: tooltip,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ClipOval(
          child: blur <= 0
              ? disc
              : BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                  child: disc,
                ),
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Üst bardaki "Silme Kuyruğu" rozeti gibi bilgi hapları.
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.borderRadius = 999,
    this.tint = AppColors.glassFill,
    this.borderColor = AppColors.glassBorder,
    this.onTap,
    this.blur = 24,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color tint;
  final Color borderColor;
  final VoidCallback? onTap;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final Widget panel = GlassPanel(
      padding: padding,
      borderRadius: borderRadius,
      tint: tint,
      borderColor: borderColor,
      blur: blur,
      child: child,
    );

    if (onTap == null) return panel;

    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: panel,
      ),
    );
  }
}

/// "Kalsın" / "Sil" damgası: kaydırma yüzdesiyle opaklığı artan, eğik,
/// çerçeveli etiket.
class SwipeStamp extends StatelessWidget {
  const SwipeStamp({
    super.key,
    required this.label,
    required this.color,
    required this.progress,
    this.alignment = Alignment.topLeft,
    this.angle = -0.22,
  });

  final String label;
  final Color color;

  /// 0.0 → görünmez, 1.0 → tam opak.
  final double progress;
  final Alignment alignment;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final double opacity = progress.clamp(0.0, 1.0);
    if (opacity <= 0.01) return const SizedBox.shrink();

    return Align(
      alignment: alignment.add(const Alignment(0.06, -0.16)),
      child: IgnorePointer(
        child: Transform.rotate(
          angle: angle,
          child: Opacity(
            opacity: opacity,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color, width: 3.0),
                color: color.withValues(alpha: 0.14),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: color.withValues(alpha: 0.28 * opacity),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Text(label, style: AppText.stamp.copyWith(color: color)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tam ekran açılır pencerelerde (önizleme, albüm seçici) kullanılan
/// üstten alta koyulaşan cam başlık.
class GlassSheetHeader extends StatelessWidget {
  const GlassSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onClose,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onClose;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(title, style: AppText.headline),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppText.footnote),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
          if (onClose != null)
            CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: onClose,
              child: const Icon(
                CupertinoIcons.xmark,
                size: 17,
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}
