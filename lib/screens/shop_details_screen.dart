import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/category_images.dart';
import '../data/shops_data.dart';
import '../models/shop.dart';
import '../services/location_service.dart';
import '../services/feedback.dart';
import '../services/sound_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import '../widgets/shop_thumb.dart';
import '../widgets/bearing_map.dart';
import '../widgets/sound_card.dart';

class ShopDetailsScreen extends StatelessWidget {
  final Shop shop;

  const ShopDetailsScreen({super.key, required this.shop});

  Future<void> _call(BuildContext context) async {
    UiFeedback.tap();
    final Uri uri = Uri(scheme: 'tel', path: shop.phone);
    try {
      final bool ok = await launchUrl(uri);
      if (!ok) {
        throw StateError('launch failed');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('مش قادر أفتح تطبيق الاتصال على الجهاز ده'),
            backgroundColor: Color(0xFF112233),
          ),
        );
      }
    }
  }

  Future<void> _openDirections(BuildContext context) async {
    if (shop.lat == null || shop.lng == null) {
      return;
    }
    final Uri uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${shop.lat},${shop.lng}',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('مش قادر أفتح الخرائط')));
      }
    }
  }

  Future<void> _openLink(BuildContext context, String url) async {
    try {
      final bool ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        throw StateError('failed');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('مش قادر أفتح الرابط ده')));
      }
    }
  }

  Widget _buildBookingButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _call(context),
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.event_available_rounded,
              color: AppColors.accent,
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(
              'احجز بالتليفون · ${shop.phone}',
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copy(BuildContext context, String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label اتنسخ'),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF112233),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LatLng? origin = LocationService.device.value;
    final bool hasCoords = shop.lat != null && shop.lng != null;
    double? km;
    int? minutes;
    if (origin != null && hasCoords) {
      km = LocationService.distanceKm(origin, LatLng(shop.lat!, shop.lng!));
      minutes = LocationService.estimatedMinutes(km);
    }

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: <Widget>[
          const AppBackdrop(),
          Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Space.screen,
                    0,
                    Space.screen,
                    Space.m,
                  ),
                  children: <Widget>[
                    _buildHeader(context),
                    const SizedBox(height: 18),
                    if (shop.rating > 0) ...<Widget>[
                      Row(
                        children: <Widget>[
                          MiniChip(
                            icon: Icons.star_rounded,
                            label: '${shop.rating} من 5',
                            color: AppColors.amber,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    Reveal(
                      delay: const Duration(milliseconds: 60),
                      child: _buildDistanceCard(
                        context,
                        km,
                        minutes,
                        hasCoords,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Reveal(
                      delay: const Duration(milliseconds: 150),
                      child: _buildCallButton(context),
                    ),
                    const SizedBox(height: 16),
                    Reveal(
                      delay: const Duration(milliseconds: 200),
                      child: SoundCard(shopId: shopAudioId(shop)),
                    ),
                    const SizedBox(height: 16),
                    Reveal(
                      delay: const Duration(milliseconds: 230),
                      child: _buildInfoCard(context),
                    ),
                    if (shop.description.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 16),
                      Reveal(
                        delay: const Duration(milliseconds: 300),
                        child: _buildAboutCard(),
                      ),
                    ],
                    if (shopAcceptsBooking(shop) &&
                        shop.phone.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 16),
                      _buildBookingButton(context),
                    ],
                    const SizedBox(height: 16),
                    _buildSourceCard(),
                    const SizedBox(height: 16),
                    _buildVerification(),
                    const SizedBox(height: 12),
                    _buildDisclaimer(),
                  ],
                ),
              ),
              _buildColophon(),
            ],
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 22,
            right: 32,
            child: ValueListenableBuilder<bool>(
              valueListenable: SoundSettings.muted,
              builder: (BuildContext context, bool muted, Widget? _) {
                return _CircleButton(
                  icon: muted
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  active: muted,
                  onTap: SoundSettings.toggle,
                );
              },
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 22,
            right: 82,
            child: _CircleButton(
              icon: Icons.arrow_forward_rounded,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final String? asset = imageForShop(shop);
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 6),
      child: SizedBox(
        height: 264,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.sheet),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Hero(
                tag: 'shop-image-${shop.name}',
                flightShuttleBuilder:
                    (
                      BuildContext ctx,
                      Animation<double> animation,
                      HeroFlightDirection dir,
                      BuildContext fromCtx,
                      BuildContext toCtx,
                    ) {
                      final Hero hero =
                          (dir == HeroFlightDirection.push
                                  ? toCtx.widget
                                  : fromCtx.widget)
                              as Hero;
                      final CurvedAnimation curve = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOutCubic,
                      );
                      return AnimatedBuilder(
                        animation: curve,
                        builder: (BuildContext c, Widget? child) {
                          final double radius =
                              lerpDouble(
                                Radii.thumb,
                                Radii.sheet,
                                curve.value,
                              ) ??
                              Radii.card;
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(radius),
                            child: Material(
                              color: Colors.transparent,
                              child: FadeTransition(
                                opacity: curve,
                                child: child,
                              ),
                            ),
                          );
                        },
                        child: hero.child,
                      );
                    },
                child: asset == null
                    ? Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: <Color>[
                              Color(0xFF0E3B3A),
                              Color(0xFF06181A),
                            ],
                          ),
                        ),
                        child: Center(
                          child: CategoryGlyph(
                            icon: iconForCategory(shop.category),
                            size: 104,
                          ),
                        ),
                      )
                    : Image.asset(
                        asset,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (BuildContext c, Object e, StackTrace? s) =>
                                Container(
                                  color: AppColors.deepTeal,
                                  child: Center(
                                    child: CategoryGlyph(
                                      icon: iconForCategory(shop.category),
                                      size: 104,
                                    ),
                                  ),
                                ),
                      ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0x66000000),
                      Color(0x00000000),
                      Color(0xE604080A),
                    ],
                    stops: <double>[0, 0.42, 1],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.image_outlined,
                        size: 12,
                        color: AppColors.text,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'صورة توضيحية للقسم',
                        style: TextStyle(fontSize: 10, color: AppColors.text),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Text(
                        shop.category,
                        style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11,
                          letterSpacing: 0.4,
                          color: AppColors.text,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      shop.name,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDistanceCard(
    BuildContext context,
    double? km,
    int? minutes,
    bool hasCoords,
  ) {
    final bool hasDistance = km != null && minutes != null;
    final LatLng? origin = LocationService.device.value;

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.route_rounded, size: 16, color: AppColors.neon),
              const SizedBox(width: 6),
              const Text(
                'المسافة والوقت المتوقع',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const Spacer(),
              if (hasDistance)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'تقريبي',
                    style: TextStyle(fontSize: 10, color: AppColors.amber),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (!hasDistance)
            Text(
              !hasCoords
                  ? 'المسافة غير متاحة — إحداثيات المحل مش متأكد منها'
                  : 'المسافة غير متاحة — محتاجين إذن الموقع',
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
            )
          else
            Row(
              children: <Widget>[
                Expanded(
                  child: _Stat(
                    value: LocationService.formatDistance(km),
                    label: shop.geoLevel == 'street' ? 'من الشارع' : 'خط مباشر',
                    icon: Icons.straighten_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                Expanded(
                  child: _Stat(
                    value: LocationService.formatMinutes(minutes),
                    label: 'بالعربية',
                    icon: Icons.schedule_rounded,
                  ),
                ),
              ],
            ),
          if (hasDistance) ...<Widget>[
            const SizedBox(height: 12),
            if (origin != null && shop.lat != null && shop.lng != null)
              BearingMap(
                from: origin,
                to: LatLng(shop.lat!, shop.lng!),
                km: km,
              ),
            const SizedBox(height: 4),
            Text(
              shop.geoLevel == 'street'
                  ? 'الإحداثيات نقطة على الشارع مش العقار بالظبط، فالمسافة تقديرية. '
                        'الوقت على متوسط سرعة داخل البلد، والمسار الحقيقي ممكن يطول.'
                  : 'محسوبة من موقعك الحالي على خط مباشر، والوقت على متوسط سرعة داخل البلد. '
                        'المسار الحقيقي ممكن يطول.',
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.muted,
                height: 1.4,
              ),
            ),
          ],
          if (hasCoords) ...<Widget>[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                UiFeedback.tap();
                _openDirections(context);
              },
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.map_outlined,
                    size: 15,
                    color: AppColors.cyan,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'الاتجاهات على خرائط جوجل',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.cyan,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.open_in_new_rounded,
                    size: 12,
                    color: AppColors.cyan,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCallButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _call(context),
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(Radii.card),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.call_rounded, color: AppColors.onAccent, size: 22),
            const SizedBox(width: 10),
            Text(
              'اتصل · ${shop.phone}',
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.onAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: <Widget>[
          _InfoRow(
            icon: Icons.location_on_outlined,
            title: 'العنوان',
            value: shop.address,
            onCopy: () => _copy(context, shop.address, 'العنوان'),
          ),
          if (shop.phone.isNotEmpty) ...<Widget>[
            const _Divider(),
            _InfoRow(
              icon: Icons.phone_outlined,
              title: 'التليفون',
              value: shop.phone,
              onCopy: () => _copy(context, shop.phone, 'الرقم'),
            ),
          ],
          if (shop.facebookUrl != null || shop.websiteUrl != null) ...<Widget>[
            const _Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.link_rounded,
                    size: 18,
                    color: AppColors.neon,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'روابط المحل',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                  const Spacer(),
                  if (shop.facebookUrl != null)
                    _LinkPill(
                      icon: Icons.facebook_rounded,
                      label: 'فيسبوك',
                      onTap: () => _openLink(context, shop.facebookUrl!),
                    ),
                  if (shop.facebookUrl != null && shop.websiteUrl != null)
                    const SizedBox(width: 8),
                  if (shop.websiteUrl != null)
                    _LinkPill(
                      icon: Icons.public_rounded,
                      label: 'الموقع',
                      onTap: () => _openLink(context, shop.websiteUrl!),
                    ),
                ],
              ),
            ),
          ],
          if (shop.hours.isNotEmpty) ...<Widget>[
            const _Divider(),
            _InfoRow(
              icon: Icons.access_time_rounded,
              title: 'المواعيد المنشورة',
              value: shop.hours,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAboutCard() {
    return GlassCard(
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel('الخدمات والنشاط'),
          const SizedBox(height: 8),
          Text(
            shop.description,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.text,
              height: 1.5,
            ),
          ),
          if (shop.keywords.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: shop.keywords.take(8).map((String keyword) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    keyword,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.muted,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSourceCard() {
    if (shop.sourceUrl == null || shop.sourceUrl!.isEmpty) {
      return const SizedBox.shrink();
    }
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          const Icon(Icons.link_rounded, size: 16, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              shop.sourceUrl!,
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerification() {
    if (shop.contactStatus == 'ok') {
      return const SizedBox.shrink();
    }
    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.amber.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.amber.withValues(alpha: 0.30)),
          ),
          child: Text(
            shop.contactStatus == 'shortPhone'
                ? 'رقم مختصر، اتأكد منه'
                : 'مفيش رقم تليفون',
            style: const TextStyle(fontSize: 10, color: AppColors.amber),
          ),
        ),
      ],
    );
  }

  /// ختام مقصود للصفحة: خط شعرة واسم الدليل وعدد المحلات.
  /// بيانات حقيقية، مش حشو، عشان الصفحة متخلصش بنص شاشة فاضية.
  Widget _buildColophon() {
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.m),
      child: Column(
        children: <Widget>[
          const Divider(height: 1, thickness: 1, color: AppColors.line),
          const SizedBox(height: Space.s),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: Space.xs),
              Text('دليل المحلات · ${shops.length} محل', style: AppType.micro),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.amber.withValues(alpha: 0.20)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline_rounded, color: AppColors.amber, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'بيانات الدلائل وأرقام التليفونات والمواعيد ممكن تتغير. اتصل بالمحل قبل الزيارة للتأكد. '
              'الصورة توضيحية للقسم مش صورة المحل نفسه.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.text,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _Stat({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 21,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 11, color: AppColors.muted),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onCopy;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.neon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.text,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null)
            GestureDetector(
              onTap: onCopy,
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: AppColors.muted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LinkPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _LinkPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.neon.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.neon.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 13, color: AppColors.neon),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.neon),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      color: Colors.white.withValues(alpha: 0.07),
      indent: 42,
      endIndent: 14,
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active
              ? AppColors.neon.withValues(alpha: 0.22)
              : Colors.black.withValues(alpha: 0.45),
          border: Border.all(
            color: active
                ? AppColors.neon.withValues(alpha: 0.7)
                : Colors.white.withValues(alpha: 0.18),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: active ? AppColors.neon : AppColors.text,
        ),
      ),
    );
  }
}
