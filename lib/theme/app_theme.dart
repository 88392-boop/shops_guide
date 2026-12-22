import 'package:flutter/material.dart';

/// ألوان وهوية التطبيق: خلفية شبه سوداء بميل للتركواز، وأكسنت نيون سماوي.
class AppColors {
  static const Color ink = Color(0xFF04080A);
  static const Color deepTeal = Color(0xFF07201F);
  static const Color tealGlow = Color(0xFF0E3B3A);
  static const Color neon = Color(0xFF35F0D0);
  static const Color cyan = Color(0xFF39C6F0);
  static const Color text = Color(0xFFEAF7F5);
  static const Color muted = Color(0xFF8FA9A7);
  static const Color amber = Color(0xFFFFC46B);

  static const LinearGradient neonGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: <Color>[neon, cyan],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: <Color>[Color(0x14FFFFFF), Color(0x08FFFFFF)],
  );
}

class AppTheme {
  static ThemeData get dark {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.neon,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.neon,
      secondary: AppColors.cyan,
      surface: const Color(0xFF0A1517),
      onSurface: AppColors.text,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.ink,
      fontFamily: 'Tajawal',
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w800,
          color: AppColors.text,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w700,
          color: AppColors.text,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Tajawal',
          color: AppColors.text,
          height: 1.5,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.text),
    );
  }
}
