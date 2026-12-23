import 'package:flutter/foundation.dart';

/// كتم الصوت: اختيار واحد بيفضل مع المستخدم وهو بيتنقّل بين الأماكن،
/// ومش بيرجع تلقائي كل ما يفتح مكان جديد.
class SoundSettings {
  SoundSettings._();

  static final ValueNotifier<bool> muted = ValueNotifier<bool>(false);

  static void toggle() => muted.value = !muted.value;
}
