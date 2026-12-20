import 'package:flutter/material.dart';

import '../data/shops_data.dart';
import '../models/shop.dart';
import 'shop_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String searchText = '';
  String selectedCategory = 'الكل';
  final TextEditingController searchController = TextEditingController();

  static const Set<String> _stopWords = {
    'انا', 'عايز', 'عاوزه', 'عايزه', 'محتاج', 'محتاجه', 'فين',
    'اقرب', 'محل', 'محلات', 'مكان', 'في', 'من', 'علي', 'على',
    'عن', 'اللي', 'مثلا', 'ممكن', 'هل', 'بيبيع', 'بتبيع',
    'للبيع', 'عاوز',
  };

  // Normalize common colloquial descriptions into related shop activities.
  static const Map<String, List<String>> _searchSynonyms = {
    'دش': ['رسيفر', 'ريسيفر', 'طبق', 'اقمار صناعيه', 'ستالايت', 'تركيب دش'],
    'رسيفر': ['دش', 'ريسيفر', 'قنوات فضائيه', 'ستالايت'],
    'ريسيفر': ['دش', 'رسيفر', 'قنوات فضائيه', 'ستالايت'],
    'طبق': ['دش', 'اطباق دش', 'اقمار صناعيه'],
    'ستالايت': ['دش', 'رسيفر', 'اقمار صناعيه'],
    'تركيب': ['تركيب دش', 'تركيبات', 'صيانه'],
    'صيانه': ['تصليح', 'اصلاح', 'خدمه صيانه'],
    'تصليح': ['صيانه', 'اصلاح'],
    'سباكه': ['ادوات صحيه', 'حنفيات', 'مواسير', 'خلاطات'],
    'حنفيه': ['حنفيات', 'خلاطات', 'سباكه'],
    'مواسير': ['سباكه', 'ادوات صحيه'],
    'كمبيوتر': ['لابتوب', 'لاب توب', 'صيانه كمبيوتر', 'قطع غيار'],
    'لاب': ['لابتوب', 'كمبيوتر', 'لاب توب'],
    'لابتوب': ['كمبيوتر', 'لاب توب', 'صيانه لابتوب'],
    'مكتبه': ['كتب', 'ادوات مكتبيه', 'طباعه', 'تصوير'],
    'طباعه': ['تصوير', 'مكتبه', 'مستندات'],
    'تصوير': ['طباعه', 'مكتبه', 'مستندات'],
    'موبايل': ['محمول', 'هواتف', 'موبايلات', 'اكسسوارات'],
    'محمول': ['موبايل', 'هواتف', 'موبايلات'],
    'شاحن': ['اكسسوارات', 'موبايلات'],
    'سماعه': ['اكسسوارات', 'موبايلات'],
    'ثلاجه': ['اجهزه كهربائيه', 'اجهزه منزليه'],
    'غساله': ['اجهزه كهربائيه', 'اجهزه منزليه'],
    'شاشه': ['تلفزيون', 'اجهزه كهربائيه', 'الكترونيات'],
    'تلفزيون': ['شاشات', 'اجهزه كهربائيه', 'الكترونيات'],
    'بقاله': ['سوبر ماركت', 'مواد غذائيه'],
    'سوبر': ['سوبر ماركت', 'بقاله', 'مواد غذائيه'],
    'منظفات': ['سوبر ماركت', 'مواد غذائيه', 'ادوات منزليه'],
    'كاوتش': ['اطارات', 'بطاريات', 'جنوط'],
    'اطارات': ['كاوتش', 'بطاريات', 'جنوط'],
    'بطاريات': ['كاوتش', 'اطارات'],
    'احذيه': ['شنط', 'ملابس'],
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String cleanText(String text) {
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

  bool _wordMatches(String searchableText, String word) {
    if (searchableText.contains(word)) {
      return true;
    }

    final alternatives = _searchSynonyms[word] ?? const <String>[];
    return alternatives.any(
      (String alternative) => searchableText.contains(cleanText(alternative)),
    );
  }

  bool _shopMatchesQuery(Shop shop, String query) {
    final normalizedQuery = cleanText(query);
    if (normalizedQuery.isEmpty) {
      return true;
    }

    final searchableText = cleanText([
      shop.name,
      shop.category,
      shop.address,
      shop.description,
      shop.keywords.join(' '),
    ].join(' '));

    final words = normalizedQuery
        .split(' ')
        .map((String word) =>
            word.startsWith('و') && word.length > 3 ? word.substring(1) : word)
        .where((String word) => word.length > 1 && !_stopWords.contains(word))
        .toList();

    if (words.isEmpty) {
      return searchableText.contains(normalizedQuery);
    }

    return words.every(
      (String word) => _wordMatches(searchableText, word),
    );
  }

  List<Shop> getFilteredShops() {
    return shops.where((Shop shop) {
      final sameCategory =
          selectedCategory == 'الكل' || shop.category == selectedCategory;
      final matchesSearch = _shopMatchesQuery(shop, searchText);
      return sameCategory && matchesSearch;
    }).toList();
  }

  Widget _fallbackShopImage(Shop shop) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconForCategory(shop.category),
        color: Colors.teal,
        size: 30,
      ),
    );
  }

  Widget _buildShopThumbnail(Shop shop) {
    final imageUrl = shop.imageUrl;
    if (imageUrl == null || imageUrl.isEmpty) {
      return _fallbackShopImage(shop);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _fallbackShopImage(shop),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = getFilteredShops();

    return Scaffold(
      appBar: AppBar(
        title: const Text('دليل محلات المنطقة'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: searchController,
              onChanged: (String value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'اكتب اسم محل أو وصف الخدمة... مثال: دش أو صيانة لابتوب',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchText.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            searchText = '';
                          });
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: categories.map((String category) {
                final isSelected = category == selectedCategory;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isSelected ? Colors.teal : Colors.white,
                      foregroundColor: isSelected ? Colors.white : Colors.teal,
                      side: const BorderSide(color: Colors.teal),
                    ),
                    child: Text(category),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                'عدد المحلات: ${result.length}',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ),
          Expanded(
            child: result.isEmpty
                ? buildEmptyResult()
                : buildShopsList(result),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyResult() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.search_off, size: 60, color: Colors.grey),
          SizedBox(height: 12),
          Text('مفيش نتايج مطابقة'),
          SizedBox(height: 6),
          Text(
            'جرّب وصف أقصر أو غيّر القسم',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget buildShopsList(List<Shop> result) {
    return ListView.builder(
      itemCount: result.length,
      itemBuilder: (BuildContext context, int index) {
        final shop = result[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            leading: _buildShopThumbnail(shop),
            title: Text(
              shop.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${shop.description.isEmpty ? shop.category : shop.description}\n${shop.address}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.arrow_back_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (BuildContext context) =>
                      ShopDetailsScreen(shop: shop),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
