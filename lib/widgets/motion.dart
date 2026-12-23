import 'package:flutter/material.dart';

/// إعدادات الحركة في مكان واحد: مدد قصيرة ومنحنى واحد،
/// واحترام إعداد "تقليل الحركة" في النظام.
class Motion {
  Motion._();

  static const Duration fast = Duration(milliseconds: 220);
  static const Duration normal = Duration(milliseconds: 380);
  static const Duration slow = Duration(milliseconds: 520);
  static const Curve curve = Curves.easeOutCubic;

  /// لو النظام طالب تقليل الحركة، بنرجّع صفر (الحركة تخلص فورًا).
  static bool reduced(BuildContext context) {
    final MediaQueryData? mq = MediaQuery.maybeOf(context);
    return mq?.disableAnimations ?? false;
  }

  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;
}
