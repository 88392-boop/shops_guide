// الكلاس ده بيمثل محل واحد وبيانات ظهوره في الدليل.
class Shop {
  final String name;
  final String category;
  final String address;
  final String phone;
  final String hours;
  final double rating;
  final double? lat;
  final double? lng;

  // بيانات إضافية للبحث الذكي والتفاصيل.
  final String description;
  final List<String> keywords;
  final String? imageUrl;
  final String? imageNote;
  final String? sourceUrl;

  const Shop({
    required this.name,
    required this.category,
    required this.address,
    required this.phone,
    required this.hours,
    required this.rating,
    this.lat,
    this.lng,
    this.description = '',
    this.keywords = const [],
    this.imageUrl,
    this.imageNote,
    this.sourceUrl,
  });
}
