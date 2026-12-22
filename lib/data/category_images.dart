// صور توضيحية لكل قسم (مش صور المحل نفسه).
// الأقسام اللي ملهاش صورة حرة مناسبة بترجع null، والتطبيق بيرسم بلاطة أيقونة بدالها.
// الصور من Wikimedia Commons بتراخيص حرة، والتفاصيل في assets/images/CREDITS.md
// وفي شاشة "عن الدليل" جوه التطبيق.
const Map<String, String> categoryImages = <String, String>{
  'صيدلية': 'assets/images/pharmacy.jpg',
  'حلاق': 'assets/images/barber.jpg',
  'مخبز': 'assets/images/bakery.jpg',
  'موبايلات': 'assets/images/mobile.jpg',
  'ميكانيكي': 'assets/images/mechanic.jpg',
  'إلكترونيات': 'assets/images/electronics.jpg',
};

/// مسار الصورة التوضيحية للقسم، أو null لو مفيش صورة حرة مناسبة.
String? imageForCategory(String category) => categoryImages[category];

const String imageCredit = 'صور توضيحية من Wikimedia Commons بتراخيص حرة';
