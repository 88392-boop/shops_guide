import 'package:flutter/material.dart';

/// الهوية: أرضية شبه سوداء، أكسنت تركوازي واحد، وباقي الشاشة هادي.
///
/// كل لون هنا له دور واحد بس. مفيش لونين قريبين من بعض
/// ومفيش أكسنت تاني بينافس التركواز.
class AppColors {
  /// الأرضية: أغمق درجة في التطبيق، هي اللي بيقف عليها كل حاجة.
  static const Color ground = Color(0xFF05090B);

  /// السطح: الكروت والأشرطة اللي فوق الأرضية.
  static const Color surface = Color(0xFF0B1315);

  /// سطح أعلى درجة، للحاجات اللي لازم تبان فوق السطح العادي.
  static const Color surfaceHigh = Color(0xFF111C1F);

  /// الأكسنت الوحيد: تركوازي. بيتستخدم للشيء المهم في الشاشة بس.
  static const Color accent = Color(0xFF2FE3C4);

  /// تركوازي مكتوم، للخلفيات الخفيفة والحدود.
  static const Color accentMuted = Color(0xFF1B6E62);

  /// الكتابة الأساسية.
  static const Color text = Color(0xFFF0F6F5);

  /// الكتابة الثانوية: العناوين الصغيرة والأوصاف.
  static const Color textDim = Color(0xFF7C928F);

  /// تحذير/ملاحظة. مش أكسنت، ومش بيتستخدم للزينة.
  static const Color warning = Color(0xFFE8B45C);

  /// الكتابة اللي بتقعد فوق الأكسنت.
  static const Color onAccent = Color(0xFF03211C);

  /// حدود رقيقة على الأسطح.
  static const Color line = Color(0x14FFFFFF);

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: <Color>[accent, Color(0xFF23C6D8)],
  );

  // أسماء قديمة، مربوطة بالأدوار الجديدة عشان باقي الشاشات تفضل شغالة.
  static const Color ink = ground;
  static const Color deepTeal = Color(0xFF071113);
  static const Color tealGlow = Color(0xFF0A2B2A);
  static const Color neon = accent;
  static const Color cyan = accentMuted;
  static const Color muted = textDim;
  static const Color amber = warning;
  static const LinearGradient neonGradient = accentGradient;
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xFF0E191B), Color(0xFF0A1214)],
  );
}

/// مقياس الخطوط: خمس درجات بس، وكل درجة ليها وزن وارتفاع سطر ثابتين.
class AppType {
  AppType._();

  /// العنوان الكبير، أطول حاجة في الشاشة.
  static const TextStyle display = TextStyle(
    fontFamily: 'Tajawal',
    fontSize: 30,
    height: 1.15,
    fontWeight: FontWeight.w800,
    color: AppColors.text,
  );

  /// عنوان جوه الشاشة (اسم المحل، عنوان الكارت الكبير).
  static const TextStyle title = TextStyle(
    fontFamily: 'Tajawal',
    fontSize: 19,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
  );

  /// النص العادي.
  static const TextStyle body = TextStyle(
    fontFamily: 'Tajawal',
    fontSize: 14,
    height: 1.55,
    fontWeight: FontWeight.w400,
    color: AppColors.text,
  );

  /// وصف/عنوان فرعي.
  static const TextStyle label = TextStyle(
    fontFamily: 'Tajawal',
    fontSize: 12.5,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.textDim,
  );

  /// ملصق صغير بأحرف مفرّقة: فوق العنوان الكبير، وتحت الأرقام.
  static const TextStyle micro = TextStyle(
    fontFamily: 'Tajawal',
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.textDim,
    letterSpacing: 0.4,
  );
}

/// مسافات واحدة على مقياس 4.
class Space {
  Space._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double s = 12;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 44;

  /// الهامش الجانبي الموحّد لكل الشاشات.
  static const double screen = 20;
}

/// الأنصاف الأقطار: صورة، كارت، شاشة.
class Radii {
  Radii._();

  static const double thumb = 14;
  static const double card = 18;
  static const double sheet = 26;
}

class AppTheme {
  static ThemeData get dark {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.accent,
      secondary: AppColors.accent,
      surface: AppColors.surface,
      onSurface: AppColors.text,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.ground,
      fontFamily: 'Tajawal',
      textTheme: const TextTheme(
        displaySmall: AppType.display,
        titleLarge: AppType.title,
        bodyMedium: AppType.body,
        labelMedium: AppType.label,
      ),
      iconTheme: const IconThemeData(color: AppColors.text),
      dividerColor: AppColors.line,
      splashFactory: NoSplash.splashFactory,
    );
  }
}
