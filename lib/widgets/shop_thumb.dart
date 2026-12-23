import 'package:flutter/material.dart';

import '../data/category_images.dart';
import '../data/shops_data.dart';
import '../models/shop.dart';
import '../theme/app_theme.dart';
import 'glass.dart';

/// صورة القسم التوضيحية، ولو مش موجودة بنرسم بلاطة أيقونة.
class ShopThumb extends StatelessWidget {
  final Shop shop;
  final double size;
  final double radius;

  const ShopThumb({
    super.key,
    required this.shop,
    this.size = 68,
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    final String? asset = imageForShop(shop);
    final Widget fallback = Center(
      child: CategoryGlyph(
        icon: iconForCategory(shop.category),
        size: size * 0.78,
      ),
    );

    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: asset == null
            ? fallback
            : Image.asset(
                asset,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
                    fallback,
              ),
      ),
    );
  }
}

/// شارة صغيرة هادية: أيقونة ونص، من غير خلفية ولا حدود.
class MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const MiniChip({
    super.key,
    required this.icon,
    required this.label,
    this.color = AppColors.textDim,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 11.5,
            height: 1.3,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
