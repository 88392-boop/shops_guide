import 'package:flutter/services.dart';

import 'sound_settings.dart';

/// أصوات النظام القصيرة والاهتزاز الخفيف.
/// بيستخدم أصوات النظام نفسها (مش ملفات)، فبتتبع إعداد "أصوات اللمس" في
/// التليفون والوضع الصامت، وبتتقفل مع كتم الصوت في التطبيق.
class UiFeedback {
  UiFeedback._();

  static bool get _on => !SoundSettings.muted.value;

  /// كليك قصير + اهتزاز خفيف لأزرار التنقّل والأزرار الرئيسية.
  static void tap() {
    if (!_on) {
      return;
    }
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  /// تِك خفيف مع الكتابة (صوت النظام، من غير ملفات).
  static void key() {
    if (!_on) {
      return;
    }
    SystemSound.play(SystemSoundType.click);
  }
}
