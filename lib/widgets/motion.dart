import 'package:flutter/material.dart';

/// الحركة: عائلة منحنى واحدة (easeOutCubic) وثلاث مدد قصيرة بس.
class Motion {
  Motion._();

  /// ضغطة/تغيّر لون.
  static const Duration fast = Duration(milliseconds: 160);

  /// ظهور عنصر أو تبديل حالة.
  static const Duration base = Duration(milliseconds: 260);

  /// دخول شاشة أو مجموعة عناصر.
  static const Duration slow = Duration(milliseconds: 420);

  static const Duration normal = base;
  static const Curve curve = Curves.easeOutCubic;

  /// لو النظام طالب تقليل الحركة، بنرجّع صفر (الحركة تخلص فورًا).
  static bool reduced(BuildContext context) {
    final MediaQueryData? mq = MediaQuery.maybeOf(context);
    return mq?.disableAnimations ?? false;
  }

  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;
}
