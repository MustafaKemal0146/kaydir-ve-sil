import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'state/app_state.dart';
import 'ui/screens/home_shell.dart';
import 'ui/screens/permission_screen.dart';
import 'ui/widgets/ambient_background.dart';

class KaydirVeSilApp extends StatelessWidget {
  const KaydirVeSilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kaydır ve Sil!',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      darkTheme: buildAppTheme(),
      themeMode: ThemeMode.dark,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery.withClampedTextScaling(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.2,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const RootGate(),
    );
  }
}

/// İzin çözülene kadar Apple tarzı açılış ekranı, sonra izin kapısı.
class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().ensurePermission();
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();

    if (!state.permissionResolved) {
      return const _SplashScreen();
    }
    if (!state.hasGalleryAccess) {
      return const PermissionScreen();
    }
    return const HomeShell();
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.black,
      body: AmbientBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _AppMark(size: 74),
              SizedBox(height: 22),
              Text('Kaydır ve Sil!', style: AppText.title),
              SizedBox(height: 10),
              CupertinoActivityIndicator(radius: 9),
            ],
          ),
        ),
      ),
    );
  }
}

/// Uygulama işareti: cam kapsül içinde çöp kutusu + kalp.
class _AppMark extends StatelessWidget {
  const _AppMark({this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF2C2C2E), Color(0xFF0A0A0F)],
        ),
        border: Border.all(color: AppColors.glassBorder, width: 0.8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.red.withValues(alpha: 0.22),
            blurRadius: 40,
            spreadRadius: 2,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(
        CupertinoIcons.delete,
        size: size * 0.44,
        color: AppColors.textPrimary,
      ),
    );
  }
}
