import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Saf OLED siyahı üzerine yerleştirilmiş derin uzay ambiyansı.
///
/// Uygulamanın her ekranında en altta durur; cam paneller bu ışığı
/// bulanıklaştırarak gerçek bir cam hissi üretir.
class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key, this.child, this.tint = AppColors.blue});

  final Widget? child;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.black),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const RepaintBoundary(child: _AmbientLayers()),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _AmbientLayers extends StatelessWidget {
  const _AmbientLayers();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.15),
              radius: 1.25,
              colors: <Color>[AppColors.deepSpace, AppColors.black],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.ambientBlue),
        ),
        DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.ambientViolet),
        ),
        DecoratedBox(
          decoration: BoxDecoration(gradient: AppGradients.ambientRed),
        ),
        // Çok ince bir vinyet, kenarları OLED siyahına çeker.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.35,
              colors: <Color>[Color(0x00000000), Color(0x99000000)],
              stops: <double>[0.55, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

/// İçerik genişliğini tabletlerde okunabilir bir sütuna sınırlar.
class ContentBounds extends StatelessWidget {
  const ContentBounds({super.key, required this.child, this.maxWidth = 560});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
