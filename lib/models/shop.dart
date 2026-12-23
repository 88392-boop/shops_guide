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

  // مستوى دقة الإحداثيات: 'address' (نقطة الشارع اللي فيها العنوان)
  // أو 'street' (نقطة الشارع المشتركة بين أكتر من محل، فالمسافة أخشن).
  final String geoLevel;

  // حالة بيانات الاتصال: ok / noPhone / shortPhone / noAddress.
  // ده فحص داخلي لاتساق البيانات، مش تأكيد إن المحل شغال.
  final String contactStatus;

  // بيانات إضافية للبحث الذكي والتفاصيل.
  final String description;
  final List<String> keywords;
  final String? imageUrl;
  final String? imageNote;
  final String? sourceUrl;

  // روابط اختيارية بتظهر كأزرار قابلة للدوس لما تكون موجودة بس.
  final String? facebookUrl;
  final String? websiteUrl;


  const Shop({
    required this.name,
    required this.category,
    required this.address,
    required this.phone,
    required this.hours,
    required this.rating,
    this.lat,
    this.lng,
    this.geoLevel = 'address',
    this.contactStatus = 'ok',
    this.description = '',
    this.keywords = const [],
    this.imageUrl,
    this.imageNote,
    this.sourceUrl,
    this.facebookUrl,
    this.websiteUrl,
  });
}
