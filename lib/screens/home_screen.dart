import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/shops_data.dart';
import '../models/shop.dart';
import '../services/feedback.dart';
import '../services/location_service.dart';
import '../services/search_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/motion.dart';
import '../widgets/neon_nav_bar.dart';
import '../widgets/shop_thumb.dart';
import 'about_screen.dart';
import 'assistant_screen.dart';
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

  List<Shop> getFilteredShops() {
    return shops.where((Shop shop) {
      final bool sameCategory =
          selectedCategory == 'الكل' || shop.category == selectedCategory;
      final bool matchesSearch = SearchService.matches(shop, searchText);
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
      backgroundColor: AppColors.ground,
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
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AssistantScreen(),
            ),
          );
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

  /// العنوان هو أعلى صوت في الشاشة: ملصق صغير فوقه، وبعده سطر واحد هادي.
  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.screen,
        Space.m,
        Space.screen,
        Space.s,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('دليل المنطقة', style: AppType.micro),
                const SizedBox(height: Space.xxs),
                Text('دليل المحلات', style: AppType.display),
                const SizedBox(height: Space.xs),
                Text(
                  'الطالبية · فيصل · الهرم — $count محل',
                  style: AppType.label,
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.s),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceHigh,
              border: Border.all(color: AppColors.line),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.accent,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.screen, Space.xs, Space.screen, 0),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: AppColors.line),
        ),
        child: TextField(
          controller: searchController,
          focusNode: searchFocus,
          textAlignVertical: TextAlignVertical.center,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            color: AppColors.text,
            fontSize: 14,
          ),
          cursorColor: AppColors.accent,
          cursorWidth: 1.5,
          onChanged: (String value) => setState(() => searchText = value),
          decoration: InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            hintText: 'اسم محل أو خدمة…',
            hintStyle: AppType.label,
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.accent,
              size: 20,
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 44),
            suffixIcon: searchText.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textDim,
                      size: 17,
                    ),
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
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.screen,
          vertical: Space.s,
        ),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: Space.xs),
        itemBuilder: (BuildContext context, int i) {
          final String category = categories[i];
          final bool selected = category == selectedCategory;
          return GestureDetector(
            onTap: () => _selectCategory(category),
            child: AnimatedContainer(
              duration: Motion.fast,
              curve: Motion.curve,
              padding: const EdgeInsets.symmetric(horizontal: Space.m),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.accent.withValues(alpha: 0.12)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? AppColors.accent.withValues(alpha: 0.45)
                      : AppColors.line,
                ),
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.accent : AppColors.textDim,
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
        padding: const EdgeInsets.fromLTRB(
            Space.screen, Space.xs, Space.screen, 130),
        children: <Widget>[
          SectionLabel('المحلات'),
          const SizedBox(height: 80),
          const Text(
            'مفيش نتايج',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: Space.xs),
          const Text(
            'جرّب كلمة أقصر',
            textAlign: TextAlign.center,
            style: AppType.label,
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
          Space.screen, Space.xs, Space.screen, 130),
      itemCount: list.length + 1,
      itemBuilder: (BuildContext context, int i) {
        if (i == 0) {
          return SectionLabel(
            tab == 2 ? 'الأقرب ليك' : 'المحلات',
            trailing: Text('${result.length} محل', style: AppType.micro),
          );
        }
        final Shop shop = list[i - 1];
        return Appear(
          index: i - 1,
          child: Padding(
            padding: const EdgeInsets.only(bottom: Space.xs),
            child: _ShopCard(shop: shop),
          ),
        );
      },
    );
  }

  Widget _buildCategoryGrid() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          Space.screen, Space.xs, Space.screen, 130),
      children: <Widget>[
        const SectionLabel('اختار القسم'),
        const SizedBox(height: Space.s),
        Wrap(
          spacing: Space.xs,
          runSpacing: Space.xs,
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
                padding: const EdgeInsets.symmetric(vertical: Space.m),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(Radii.card),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  children: <Widget>[
                    CategoryGlyph(
                      icon: category == 'الكل'
                          ? Icons.apps_rounded
                          : iconForCategory(category),
                      size: 40,
                    ),
                    const SizedBox(height: Space.s),
                    Text(
                      category,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('$count محل', style: AppType.micro),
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
      radius: Radii.card,
      padding: const EdgeInsets.all(Space.s),
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder<void>(
            transitionDuration: Motion.slow,
            pageBuilder: (_, _, _) => ShopDetailsScreen(shop: shop),
            transitionsBuilder: (_, Animation<double> a, _, Widget child) {
              final CurvedAnimation curve =
                  CurvedAnimation(parent: a, curve: Motion.curve);
              return FadeTransition(
                opacity: curve,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.03),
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
            child: ShopThumb(
              shop: shop,
              size: 64,
              radius: Radii.thumb,
            ),
          ),
          const SizedBox(width: Space.s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  shop.category,
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 11.5,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: AppColors.accentMuted,
                  ),
                ),
                const SizedBox(height: Space.xxs),
                Text(
                  shop.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label,
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              if (origin != null && hasCoords)
                Text(
                  LocationService.formatDistance(
                    LocationService.distanceKm(
                        origin, LatLng(shop.lat!, shop.lng!)),
                  ),
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDim,
                  ),
                ),
              if (origin != null && hasCoords) const SizedBox(height: Space.xs),
              _CallButton(phone: shop.phone),
            ],
          ),
        ],
      ),
    );
  }
}

/// زرار اتصال صغير على الكارت: حد أكسنت رفيع وأيقونة، من غير توهّج.
/// بيدّي نفس إحساس "دوس عشان تكلم" من غير ما يبقى هو أعلى صوت في الكارت.
class _CallButton extends StatelessWidget {
  final String phone;

  const _CallButton({required this.phone});

  Future<void> _call() async {
    UiFeedback.tap();
    try {
      await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (_) {
      // على الويب أو لو الجهاز مش بيدعم الاتصال، الزرار بيفضل شكله صح
      // ومش بنوعد بحاجة مش بتحصل.
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _call,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.38),
          ),
        ),
        child: const Icon(
          Icons.call_rounded,
          size: 18,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
