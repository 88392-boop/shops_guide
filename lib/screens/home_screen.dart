import 'package:flutter/material.dart';

import '../data/shops_data.dart';
import '../models/shop.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/neon_nav_bar.dart';
import '../widgets/shop_thumb.dart';
import 'about_screen.dart';
import 'shop_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocus = FocusNode();

  String searchText = '';
  String selectedCategory = 'الكل';
  int tab = 0;

  static const Set<String> _stopWords = <String>{
    'انا', 'عايز', 'عاوزه', 'عايزه', 'محتاج', 'محتاجه', 'فين',
    'اقرب', 'محل', 'محلات', 'مكان', 'في', 'من', 'علي', 'على',
    'عن', 'اللي', 'مثلا', 'ممكن', 'هل', 'بيبيع', 'بتبيع',
    'للبيع', 'عاوز',
  };

  static const Map<String, List<String>> _searchSynonyms = <String, List<String>>{
    'دش': <String>['رسيفر', 'ريسيفر', 'طبق', 'اقمار صناعيه', 'ستالايت', 'تركيب دش'],
    'رسيفر': <String>['دش', 'ريسيفر', 'قنوات فضائيه', 'ستالايت'],
    'ريسيفر': <String>['دش', 'رسيفر', 'قنوات فضائيه', 'ستالايت'],
    'طبق': <String>['دش', 'اطباق دش', 'اقمار صناعيه'],
    'ستالايت': <String>['دش', 'ريسيفر', 'اقمار صناعيه'],
    'تركيب': <String>['تركيب دش', 'تركيبات', 'صيانه'],
    'صيانه': <String>['تصليح', 'اصلاح', 'خدمه صيانه'],
    'تصليح': <String>['صيانه', 'اصلاح'],
    'سباكه': <String>['ادوات صحيه', 'حنفيات', 'مواسير', 'خلاطات'],
    'حنفيه': <String>['حنفيات', 'خلاطات', 'سباكه'],
    'مواسير': <String>['سباكه', 'ادوات صحيه'],
    'كمبيوتر': <String>['لابتوب', 'لاب توب', 'صيانه كمبيوتر', 'قطع غيار'],
    'لاب': <String>['لابتوب', 'كمبيوتر', 'لاب توب'],
    'لابتوب': <String>['كمبيوتر', 'لاب توب', 'صيانه لابتوب'],
    'مكتبه': <String>['كتب', 'ادوات مكتبيه', 'طباعه', 'تصوير'],
    'طباعه': <String>['تصوير', 'مكتبه', 'مستندات'],
    'تصوير': <String>['طباعه', 'مكتبه', 'مستندات'],
    'موبايل': <String>['محمول', 'هواتف', 'موبايلات', 'اكسسوارات'],
    'محمول': <String>['موبايل', 'هواتف', 'موبايلات'],
    'شاحن': <String>['اكسسوارات', 'موبايلات'],
    'سماعه': <String>['اكسسوارات', 'موبايلات'],
    'ثلاجه': <String>['اجهزه كهربائيه', 'اجهزه منزليه'],
    'غساله': <String>['اجهزه كهربائيه', 'اجهزه منزليه'],
    'شاشه': <String>['تلفزيون', 'اجهزه كهربائيه', 'الكترونيات'],
    'تلفزيون': <String>['شاشات', 'اجهزه كهربائيه', 'الكترونيات'],
    'بقاله': <String>['سوبر ماركت', 'مواد غذائيه'],
    'سوبر': <String>['سوبر ماركت', 'بقاله', 'مواد غذائيه'],
    'منظفات': <String>['سوبر ماركت', 'مواد غذائيه', 'ادوات منزليه'],
    'كاوتش': <String>['اطارات', 'بطاريات', 'جنوط'],
    'اطارات': <String>['كاوتش', 'بطاريات', 'جنوط'],
    'بطاريات': <String>['كاوتش', 'اطارات'],
    'احذيه': <String>['شنط', 'ملابس'],
  };

  @override
  void initState() {
    super.initState();
    LocationService.ensurePosition();
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocus.dispose();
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
    final List<String> alternatives = _searchSynonyms[word] ?? const <String>[];
    return alternatives.any(
      (String alternative) => searchableText.contains(cleanText(alternative)),
    );
  }

  bool _shopMatchesQuery(Shop shop, String query) {
    final String normalizedQuery = cleanText(query);
    if (normalizedQuery.isEmpty) {
      return true;
    }

    final String searchableText = cleanText(<String>[
      shop.name,
      shop.category,
      shop.address,
      shop.description,
      shop.keywords.join(' '),
    ].join(' '));

    final List<String> words = normalizedQuery
        .split(' ')
        .map((String word) =>
            word.startsWith('و') && word.length > 3 ? word.substring(1) : word)
        .where((String word) =>
            word.length > 1 && !_stopWords.contains(word))
        .toList();

    if (words.isEmpty) {
      return searchableText.contains(normalizedQuery);
    }

    return words.every((String word) => _wordMatches(searchableText, word));
  }

  List<Shop> getFilteredShops() {
    return shops.where((Shop shop) {
      final bool sameCategory =
          selectedCategory == 'الكل' || shop.category == selectedCategory;
      final bool matchesSearch = _shopMatchesQuery(shop, searchText);
      return sameCategory && matchesSearch;
    }).toList();
  }

  List<Shop> _sortedByDistance(List<Shop> list) {
    final LatLng? origin = LocationService.device.value;
    if (origin == null) {
      return list;
    }
    final List<Shop> sorted = List<Shop>.of(list);
    sorted.sort((Shop a, Shop b) {
      final double da = (a.lat != null && a.lng != null)
          ? LocationService.distanceKm(origin, LatLng(a.lat!, a.lng!))
          : double.infinity;
      final double db = (b.lat != null && b.lng != null)
          ? LocationService.distanceKm(origin, LatLng(b.lat!, b.lng!))
          : double.infinity;
      return da.compareTo(db);
    });
    return sorted;
  }

  void _selectCategory(String category) {
    setState(() {
      selectedCategory = category;
      tab = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Shop> result = getFilteredShops();

    return Scaffold(
      backgroundColor: AppColors.ink,
      extendBody: true,
      body: Stack(
        children: <Widget>[
          const AppBackdrop(),
          SafeArea(
            bottom: false,
            child: Column(
              children: <Widget>[
                _buildHeader(result.length),
                if (tab != 3) _buildSearchBar(),
                if (tab != 3) _buildCategoryStrip(),
                Expanded(child: _buildBody(result)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NeonNavBar(
        index: tab,
        onSelect: (int i) => setState(() => tab = i),
        onCenterTap: () {
          setState(() => tab = 0);
          searchFocus.requestFocus();
        },
        items: const <NavItem>[
          NavItem(Icons.home_rounded, 'الرئيسية'),
          NavItem(Icons.grid_view_rounded, 'الأقسام'),
          NavItem(Icons.near_me_rounded, 'الأقرب'),
          NavItem(Icons.info_outline_rounded, 'الدليل'),
        ],
      ),
    );
  }

  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'دليل محلات المنطقة',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'الطالبية • فيصل • الهرم — $count محل',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.neonGradient,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.neon.withValues(alpha: 0.35),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Icon(Icons.storefront_rounded,
                color: Color(0xFF04211F), size: 23),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
      child: GlassCard(
        radius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        blur: 12,
        child: TextField(
          controller: searchController,
          focusNode: searchFocus,
          style: const TextStyle(color: AppColors.text, fontSize: 14),
          cursorColor: AppColors.neon,
          onChanged: (String value) => setState(() => searchText = value),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: 'اكتب اسم محل أو وصف الخدمة... مثال: دش أو صيانة لابتوب',
            hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
            icon: const Icon(Icons.search_rounded,
                color: AppColors.neon, size: 22),
            suffixIcon: searchText.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.muted, size: 18),
                    onPressed: () {
                      searchController.clear();
                      setState(() => searchText = '');
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryStrip() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) {
          final String category = categories[i];
          final bool selected = category == selectedCategory;
          return GestureDetector(
            onTap: () => _selectCategory(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: selected ? AppColors.neonGradient : null,
                color: selected ? null : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : Colors.white.withValues(alpha: 0.10),
                ),
                boxShadow: selected
                    ? <BoxShadow>[
                        BoxShadow(
                          color: AppColors.neon.withValues(alpha: 0.35),
                          blurRadius: 18,
                        ),
                      ]
                    : null,
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? const Color(0xFF04211F) : AppColors.muted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(List<Shop> result) {
    if (tab == 3) {
      return const AboutContent();
    }
    if (tab == 1) {
      return _buildCategoryGrid();
    }

    final List<Shop> list = tab == 2 ? _sortedByDistance(result) : result;

    if (list.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 130),
        children: <Widget>[
          SectionLabel(
            'المحلات',
            trailing: Text(
              'عدد المحلات: ${result.length}',
              style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 70),
          Center(
            child: Column(
              children: <Widget>[
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: const Icon(Icons.search_off_rounded,
                      size: 36, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                const Text(
                  'مفيش نتايج مطابقة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'جرّب وصف أقصر أو غيّر القسم',
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 130),
      itemCount: list.length + 1,
      itemBuilder: (BuildContext context, int i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10, top: 2),
            child: SectionLabel(
              tab == 2 ? 'الأقرب ليك' : 'المحلات',
              trailing: Text(
                'عدد المحلات: ${result.length}',
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ),
          );
        }
        final Shop shop = list[i - 1];
        return Appear(
          index: i - 1,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ShopCard(shop: shop),
          ),
        );
      },
    );
  }

  Widget _buildCategoryGrid() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 130),
      children: <Widget>[
        const SectionLabel('اختار القسم'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: categories.map((String category) {
            final int count =
                shops.where((Shop s) => s.category == category).length;
            if (category != 'الكل' && count == 0) {
              return const SizedBox.shrink();
            }
            return GestureDetector(
              onTap: () => _selectCategory(category),
              child: Container(
                width: 104,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(18),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.09)),
                ),
                child: Column(
                  children: <Widget>[
                    CategoryGlyph(
                      icon: category == 'الكل'
                          ? Icons.apps_rounded
                          : iconForCategory(category),
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      category,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$count محل',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ShopCard extends StatelessWidget {
  final Shop shop;

  const _ShopCard({required this.shop});

  @override
  Widget build(BuildContext context) {
    final LatLng? origin = LocationService.device.value;
    final bool hasCoords = shop.lat != null && shop.lng != null;

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(11),
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 420),
            pageBuilder: (_, _, _) => ShopDetailsScreen(shop: shop),
            transitionsBuilder: (_, Animation<double> a, _, Widget child) {
              final CurvedAnimation curve =
                  CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
              return FadeTransition(
                opacity: curve,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.06),
                    end: Offset.zero,
                  ).animate(curve),
                  child: child,
                ),
              );
            },
          ),
        );
      },
      child: Row(
        children: <Widget>[
          Hero(
            tag: 'shop-image-${shop.name}',
            child: ShopThumb(shop: shop, size: 72, radius: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  shop.category,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.neon),
                ),
                const SizedBox(height: 5),
                Text(
                  shop.address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.muted,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              if (origin != null && hasCoords)
                MiniChip(
                  icon: Icons.near_me_rounded,
                  label: LocationService.formatDistance(
                    LocationService.distanceKm(origin, LatLng(shop.lat!, shop.lng!)),
                  ),
                )
              else
                MiniChip(
                  icon: Icons.phone_rounded,
                  label: shop.phone,
                  color: AppColors.cyan,
                ),
              const SizedBox(height: 14),
              const Icon(Icons.chevron_left_rounded,
                  color: AppColors.muted, size: 18),
            ],
          ),
        ],
      ),
    );
  }
}
