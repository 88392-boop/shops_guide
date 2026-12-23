import '../data/shops_data.dart';
import '../models/shop.dart';

/// محرك بحث محلي: بيفهم جزء من الاسم، كلمة قسم، أو كلمات من الوصف.
/// كله أوفلاين، مفيش أي طلب شبكة.
class SearchService {
  SearchService._();

  static const Set<String> _stopWords = <String>{
    'انا', 'عايز', 'عاوزه', 'عايزه', 'محتاج', 'محتاجه', 'فين', 'فيه', 'فيها',
    'اقرب', 'قريب', 'قريبة', 'محل', 'محلات', 'مكان', 'اماكن', 'في', 'من',
    'علي', 'على', 'عن', 'اللي', 'مثلا', 'ممكن', 'هل', 'بيبيع', 'بتبيع',
    'للبيع', 'عاوز', 'لي', 'ليا', 'عندك', 'عندكم', 'يا', 'هو', 'هي', 'ده',
  };

  /// مرادفات شائعة: الكلمة اللي الناس بتقولها -> كلمات تانية تدور عليها.
  static const Map<String, List<String>> synonyms = <String, List<String>>{
    'دش': <String>['رسيفر', 'ريسيفر', 'طبق', 'اقمار صناعيه', 'ستالايت'],
    'رسيفر': <String>['دش', 'ريسيفر', 'قنوات فضائيه', 'ستالايت'],
    'قناه': <String>['دش', 'رسيفر', 'ستالايت'],
    'صيانه': <String>['تصليح', 'اصلاح'],
    'تصليح': <String>['صيانه', 'اصلاح'],
    'سباكه': <String>['ادوات صحيه', 'حنفيات', 'مواسير', 'خلاطات'],
    'حنفيه': <String>['حنفيات', 'خلاطات', 'سباكه'],
    'مواسير': <String>['سباكه', 'ادوات صحيه'],
    'كمبيوتر': <String>['لابتوب', 'لاب توب', 'قطع غيار'],
    'لابتوب': <String>['كمبيوتر', 'لاب توب'],
    'مكتبه': <String>['كتب', 'ادوات مكتبيه', 'طباعه', 'تصوير'],
    'طباعه': <String>['تصوير', 'مكتبه', 'مستندات'],
    'موبايل': <String>['محمول', 'هواتف', 'موبايلات', 'اكسسوارات'],
    'شاحن': <String>['اكسسوارات', 'موبايلات'],
    'ثلاجه': <String>['اجهزه كهربائيه', 'اجهزه منزليه'],
    'غساله': <String>['اجهزه كهربائيه', 'اجهزه منزليه'],
    'شاشه': <String>['تلفزيون', 'اجهزه كهربائيه', 'الكترونيات'],
    'تلفزيون': <String>['شاشات', 'اجهزه كهربائيه', 'الكترونيات'],
    'بقاله': <String>['سوبر ماركت', 'مواد غذائيه'],
    'سوبر': <String>['سوبر ماركت', 'بقاله'],
    'كاوتش': <String>['اطارات', 'بطاريات'],
    'اطارات': <String>['كاوتش', 'بطاريات'],
    'قهوه': <String>['كافيه', 'كافي'],
    'كافي': <String>['كافيه', 'قهوه'],
    'جيم': <String>['جيم', 'رياضه', 'زومبا'],
    'رياضه': <String>['جيم', 'زومبا'],
    'اكل': <String>['مطعم', 'مطاعم'],
    'مطاعم': <String>['مطعم', 'اكل'],
    'حلاق': <String>['صالون', 'حلاقه'],
    'قص': <String>['حلاق', 'صالون'],
    'عيش': <String>['مخبز', 'خبز'],
    'دوا': <String>['صيدليه', 'صيدلية'],
    'صيدليه': <String>['صيدلية'],
  };

  static String clean(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _haystack(Shop shop) => clean(<String>[
        shop.name,
        shop.category,
        shop.address,
        shop.description,
        shop.keywords.join(' '),
      ].join(' '));

  static bool _wordMatches(String haystack, String word) {
    if (haystack.contains(word)) {
      return true;
    }
    final List<String> alts = synonyms[word] ?? const <String>[];
    return alts.any((String a) => haystack.contains(clean(a)));
  }

  static List<String> words(String query) {
    final String q = clean(query);
    if (q.isEmpty) {
      return const <String>[];
    }
    return q
        .split(' ')
        .map((String w) => w.startsWith('و') && w.length > 3 ? w.substring(1) : w)
        .where((String w) => w.length > 1 && !_stopWords.contains(w))
        .toList();
  }

  static bool matches(Shop shop, String query) {
    final String q = clean(query);
    if (q.isEmpty) {
      return true;
    }
    final String hay = _haystack(shop);
    final List<String> ws = words(query);
    if (ws.isEmpty) {
      return hay.contains(q);
    }
    return ws.every((String w) => _wordMatches(hay, w));
  }

  static List<Shop> search(String query) =>
      shops.where((Shop s) => matches(s, query)).toList();

  /// أقرب قسم للكلام: بيرجع اسم القسم لو الكلام فيه كلمة قسم أو مرادفها.
  static String? categoryIn(String query) {
    final String q = clean(query);
    if (q.isEmpty) {
      return null;
    }
    for (final String cat in categories) {
      if (cat == 'الكل') {
        continue;
      }
      if (q.contains(clean(cat))) {
        return cat;
      }
    }
    final List<String> ws = q.split(' ');
    for (final String w in ws) {
      final List<String> alts = synonyms[w] ?? const <String>[];
      for (final String cat in categories) {
        if (cat == 'الكل') {
          continue;
        }
        final String c = clean(cat);
        if (alts.any((String a) => clean(a) == c || clean(a).contains(c) || c.contains(clean(a)))) {
          return cat;
        }
      }
    }
    return null;
  }
}
