import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Apple Dark Mode / visionOS paleti.
///
/// Tüm renkler tek yerden yönetilir; hiçbir ekran ham renk kullanmaz.
class AppColors {
  const AppColors._();

  static const Color black = Color(0xFF000000);
  static const Color deepSpace = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF1C1C1E);
  static const Color surfaceElevated = Color(0xFF2C2C2E);

  /// Sistem uyumlu vurgu renkleri.
  static const Color green = Color(0xFF30D158);
  static const Color red = Color(0xFFFF453A);
  static const Color yellow = Color(0xFFFFD60A);
  static const Color blue = Color(0xFF0A84FF);
  static const Color purple = Color(0xFFBF5AF2);

  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0x99EBEBF5);
  static const Color textTertiary = Color(0x66EBEBF5);

  static const Color separator = Color(0x1FFFFFFF);

  /// Buzlu cam dolgusu: Colors.white.withOpacity(0.08)
  static const Color glassFill = Color(0x14FFFFFF);

  /// Buzlu cam ince parlak kenarlık: Colors.white.withOpacity(0.14)
  static const Color glassBorder = Color(0x24FFFFFF);

  /// Cam üzerindeki üst ışık yansıması.
  static const Color glassHighlight = Color(0x1AFFFFFF);

  static const Color scrim = Color(0xCC000000);
}

/// SF Pro hissiyatı veren sıkı harf aralıklı tipografi.
class AppText {
  const AppText._();

  static const TextStyle display = TextStyle(
    fontSize: 34,
    height: 1.08,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.1,
    color: AppColors.textPrimary,
  );

  static const TextStyle largeTitle = TextStyle(
    fontSize: 30,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.9,
    color: AppColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: AppColors.textPrimary,
  );

  static const TextStyle headline = TextStyle(
    fontSize: 17,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 15,
    height: 1.35,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle callout = TextStyle(
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.3,
    color: AppColors.textSecondary,
  );

  static const TextStyle footnote = TextStyle(
    fontSize: 12.5,
    height: 1.3,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.2,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: AppColors.textTertiary,
  );

  /// Metrik sayıları için (istatistik kartları, sayaçlar).
  static const TextStyle metric = TextStyle(
    fontSize: 32,
    height: 1.0,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.2,
    color: AppColors.textPrimary,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  static const TextStyle metricSmall = TextStyle(
    fontSize: 20,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: AppColors.textPrimary,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  /// Damga (KALSIN / SİL) yazısı.
  static const TextStyle stamp = TextStyle(
    fontSize: 26,
    height: 1.0,
    fontWeight: FontWeight.w800,
    letterSpacing: 2.4,
  );
}

class AppGradients {
  const AppGradients._();

  /// OLED siyahı üzerine derin uzay grisi radyal ambiyans.
  static const RadialGradient ambientBlue = RadialGradient(
    center: Alignment(-0.85, -0.75),
    radius: 1.15,
    colors: <Color>[Color(0x33134E8C), Color(0x00000000)],
  );

  static const RadialGradient ambientRed = RadialGradient(
    center: Alignment(0.95, 0.9),
    radius: 1.05,
    colors: <Color>[Color(0x2E8C1F1A), Color(0x00000000)],
  );

  static const RadialGradient ambientViolet = RadialGradient(
    center: Alignment(0.9, -0.9),
    radius: 0.95,
    colors: <Color>[Color(0x26702F8C), Color(0x00000000)],
  );

  /// Kart üstündeki bilgi okunabilirliği için scrim.
  static const LinearGradient cardScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      Color(0x8C000000),
      Color(0x00000000),
      Color(0x00000000),
      Color(0xB3000000),
    ],
    stops: <double>[0.0, 0.28, 0.55, 1.0],
  );

  /// Cam yüzeylerde üstten alta ince ışık.
  static const LinearGradient glassSheen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0x1FFFFFFF), Color(0x05FFFFFF)],
  );
}

/// Global Cupertino/Material köprüsü.
///
/// Material, Cupertino widget'ları (CupertinoAlertDialog, CupertinoPicker,
/// CupertinoSwitch...) için tema sağlamak amacıyla kullanılır.
ThemeData buildAppTheme() {
  const ColorScheme scheme = ColorScheme.dark(
    primary: AppColors.blue,
    secondary: AppColors.green,
    surface: AppColors.surface,
    error: AppColors.red,
    onPrimary: AppColors.black,
    onSurface: AppColors.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.black,
    canvasColor: AppColors.deepSpace,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    fontFamily: null,
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.blue,
      scaffoldBackgroundColor: AppColors.black,
      barBackgroundColor: AppColors.deepSpace,
      textTheme: CupertinoTextThemeData(
        textStyle: AppText.body,
        navTitleTextStyle: AppText.headline,
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: AppText.display,
      titleLarge: AppText.title,
      titleMedium: AppText.headline,
      bodyMedium: AppText.body,
      bodySmall: AppText.callout,
      labelSmall: AppText.caption,
    ),
    iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 22),
  );
}
