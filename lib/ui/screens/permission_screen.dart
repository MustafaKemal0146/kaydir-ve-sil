import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../widgets/ambient_background.dart';
import '../widgets/glass.dart';

/// Galeri izni verilmediğinde gösterilen minimalist karşılama ekranı.
class PermissionScreen extends StatelessWidget {
  const PermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final bool denied = state.permission == PermissionState.denied;
    final double bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.black,
      body: AmbientBackground(
        child: SafeArea(
          child: ContentBounds(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24 + bottomInset,
              ),
              child: Column(
                children: <Widget>[
                  const Spacer(),
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[Color(0xFF2C2C2E), Color(0xFF0A0A0F)],
                      ),
                      border: Border.all(
                        color: AppColors.glassBorder,
                        width: 0.8,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.blue.withValues(alpha: 0.28),
                          blurRadius: 48,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.images,
                      size: 42,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 34),
                  const Text(
                    'Galerine erişmemiz\ngerekiyor',
                    textAlign: TextAlign.center,
                    style: AppText.largeTitle,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    denied
                        ? 'İzin kalıcı olarak reddedilmiş. Kaydır ve Sil!, '
                            'fotoğraflarını temizleyebilmek için galerine '
                            'erişmeli. Ayarlardan izni açabilirsin.'
                        : 'Fotoğraflarını ve videolarını cihazından hiçbir '
                            'yere yüklemiyoruz. Her şey telefonunda kalır; '
                            'sadece kaydırıp temizlemene yardım ederiz.',
                    textAlign: TextAlign.center,
                    style: AppText.callout.copyWith(height: 1.45),
                  ),
                  const SizedBox(height: 30),
                  GlassPanel(
                    borderRadius: 22,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: const <Widget>[
                        _PermissionBullet(
                          icon: LucideIcons.scan,
                          text: 'Galeri okuma izni: küçük resimleri göstermek için',
                        ),
                        SizedBox(height: 12),
                        _PermissionBullet(
                          icon: LucideIcons.trash2,
                          text: 'Silme izni: sadece onay verdiğinde, sistem penceresiyle',
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      onPressed: state.permissionLoading
                          ? null
                          : () async {
                              await state.requestPermission();
                            },
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      borderRadius: BorderRadius.circular(18),
                      color: AppColors.green,
                      disabledColor: AppColors.green.withValues(alpha: 0.4),
                      child: state.permissionLoading
                          ? const CupertinoActivityIndicator(
                              radius: 9,
                              color: AppColors.black,
                            )
                          : const Text(
                              'Galeriye Erişim İzni Ver',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                                color: AppColors.black,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoButton(
                      onPressed: () => state.openSystemSettings(),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      borderRadius: BorderRadius.circular(18),
                      color: Colors.white.withValues(alpha: 0.08),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const <Widget>[
                          Icon(
                            LucideIcons.settings,
                            size: 16,
                            color: AppColors.textPrimary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Ayarları Aç',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.4,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionBullet extends StatelessWidget {
  const _PermissionBullet({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 15, color: AppColors.blue),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: AppText.footnote.copyWith(
              height: 1.35,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
