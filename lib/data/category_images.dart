import 'shops_data.dart';
import '../models/shop.dart';

// صور توضيحية لكل قسم (مش صور المحلات نفسها).
// الملف ده بيتولّد من tool/generate_images_manifest.py — متعدّلوش بإيد.
// كل قسم ليه أكتر من صورة، والمحلات اللي جنب بعض في نفس القسم
// بتاخد صور مختلفة (بالترتيب جوه القسم).
// التراخيص في assets/images/CREDITS.md وفي شاشة "عن الدليل".

const Map<String, List<String>> categoryImages = <String, List<String>>{
  'جيم': <String>['assets/images/gym-1.jpg', 'assets/images/gym-2.jpg', 'assets/images/gym-3.jpg'],
  'صيدلية': <String>['assets/images/pharmacy-1.jpg', 'assets/images/pharmacy-2.jpg', 'assets/images/pharmacy-3.jpg'],
  'مطعم': <String>['assets/images/restaurant-1.jpg', 'assets/images/restaurant-2.jpg', 'assets/images/restaurant-3.jpg'],
  'كافيه': <String>['assets/images/cafe-1.jpg', 'assets/images/cafe-2.jpg', 'assets/images/cafe-3.jpg'],
  'سوبر ماركت': <String>['assets/images/supermarket-1.jpg', 'assets/images/supermarket-2.jpg', 'assets/images/supermarket-3.jpg'],
  'حلاق': <String>['assets/images/barber-1.jpg', 'assets/images/barber-2.jpg', 'assets/images/barber-3.jpg'],
  'مخبز': <String>['assets/images/bakery-1.jpg', 'assets/images/bakery-2.jpg', 'assets/images/bakery-3.jpg'],
  'موبايلات': <String>['assets/images/mobile-1.jpg', 'assets/images/mobile-2.jpg', 'assets/images/mobile-3.jpg'],
  'ملابس': <String>['assets/images/clothing-1.jpg', 'assets/images/clothing-2.jpg', 'assets/images/clothing-3.jpg'],
  'ميكانيكي': <String>['assets/images/mechanic-1.jpg', 'assets/images/mechanic-2.jpg', 'assets/images/mechanic-3.jpg'],
  'إلكترونيات': <String>['assets/images/electronics-1.jpg', 'assets/images/electronics-2.jpg', 'assets/images/electronics-3.jpg'],
  'دش ورسيفرات': <String>['assets/images/satellite-1.jpg', 'assets/images/satellite-2.jpg', 'assets/images/satellite-3.jpg'],
  'أدوات منزلية': <String>['assets/images/houseware-1.jpg', 'assets/images/houseware-2.jpg', 'assets/images/houseware-3.jpg'],
  'أدوات صحية': <String>['assets/images/plumbing-1.jpg', 'assets/images/plumbing-2.jpg', 'assets/images/plumbing-3.jpg'],
  'مكتبات وطباعة': <String>['assets/images/stationery-1.jpg', 'assets/images/stationery-2.jpg', 'assets/images/stationery-3.jpg'],
  'أجهزة كهربائية': <String>['assets/images/appliance-1.jpg', 'assets/images/appliance-2.jpg', 'assets/images/appliance-3.jpg'],
  'كاوتش وبطاريات': <String>['assets/images/tyre-1.jpg', 'assets/images/tyre-2.jpg', 'assets/images/tyre-3.jpg'],
  'أخرى': <String>['assets/images/other-1.jpg', 'assets/images/other-2.jpg', 'assets/images/other-3.jpg'],
};

/// صورة القسم التوضيحية للمحل، أو null لو مفيش صور حرة للقسم ده.
/// الاختيار بيدور على المحلات في نفس القسم عشان الجيران ما ياخدوش نفس الصورة.
String? imageForShop(Shop shop) {
  final List<String>? list = categoryImages[shop.category];
  if (list == null || list.isEmpty) {
    return null;
  }
  final List<Shop> same = shops.where((Shop s) => s.category == shop.category).toList();
  final int i = same.indexOf(shop);
  return list[(i < 0 ? 0 : i) % list.length];
}

const String imageCredit = 'صور توضيحية من Wikimedia Commons بتراخيص حرة';
