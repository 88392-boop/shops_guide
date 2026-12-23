import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/location_service.dart';
import '../theme/app_theme.dart';

/// مخطط اتجاه ومسافة (مش خريطة شوارع): نقطتك، نقطة المكان، خط بينهم،
/// والمسافة والاتجاه. كله محسوب محليًا من الإحداثيات، مفيش خرائط ولا شبكة.
class BearingMap extends StatelessWidget {
  final LatLng from;
  final LatLng to;
  final double km;

  const BearingMap({
    super.key,
    required this.from,
    required this.to,
    required this.km,
  });

  static double bearingDegrees(LatLng a, LatLng b) {
    final double phi1 = a.lat * math.pi / 180;
    final double phi2 = b.lat * math.pi / 180;
    final double dLng = (b.lng - a.lng) * math.pi / 180;
    final double y = math.sin(dLng) * math.cos(phi2);
    final double x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLng);
    final double deg = math.atan2(y, x) * 180 / math.pi;
    return (deg + 360) % 360;
  }

  static String compass(double deg) {
    const List<String> names = <String>[
      'شمال', 'شمال شرق', 'شرق', 'جنوب شرق',
      'جنوب', 'جنوب غرب', 'غرب', 'شمال غرب',
    ];
    return names[((deg + 22.5) % 360) ~/ 45];
  }

  @override
  Widget build(BuildContext context) {
    final double bearing = bearingDegrees(from, to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          height: 132,
          width: double.infinity,
          child: CustomPaint(painter: _BearingPainter(bearing: bearing)),
        ),
        const SizedBox(height: 6),
        Row(
          children: <Widget>[
            const Icon(Icons.explore_outlined, size: 14, color: AppColors.neon),
            const SizedBox(width: 6),
            Text(
              '${compass(bearing)} · ${bearing.toStringAsFixed(0)}° · ${LocationService.formatDistance(km)}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Text(
          'مخطط اتجاه ومسافة محسوب من الإحداثيات، مش خريطة شوارع',
          style: TextStyle(fontSize: 9.5, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _BearingPainter extends CustomPainter {
  final double bearing;
  _BearingPainter({required this.bearing});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2 + 6);
    final double r = math.min(size.width, size.height) / 2 - 18;

    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.10);
    canvas.drawCircle(center, r, ring);
    canvas.drawCircle(center, r * 0.62, ring);

    final TextPainter north = TextPainter(
      text: const TextSpan(
        text: 'ش',
        style: TextStyle(fontSize: 9, color: AppColors.muted),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    north.paint(canvas, Offset(center.dx - 4, center.dy - r - 14));

    canvas.drawCircle(center, 6, Paint()..color = AppColors.cyan);
    canvas.drawCircle(
      center,
      11,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.cyan.withValues(alpha: 0.45),
    );

    final double rad = (bearing - 90) * math.pi / 180;
    final Offset shop =
        center + Offset(math.cos(rad), math.sin(rad)) * (r * 0.72);

    final Paint line = Paint()
      ..strokeWidth = 2
      ..shader = const LinearGradient(
        colors: <Color>[AppColors.cyan, AppColors.neon],
      ).createShader(Rect.fromPoints(center, shop));
    canvas.drawLine(center, shop, line);

    final double back = rad + math.pi * 0.86;
    final double back2 = rad - math.pi * 0.86;
    final Path arrow = Path()
      ..moveTo(shop.dx, shop.dy)
      ..lineTo(shop.dx + math.cos(back) * 11, shop.dy + math.sin(back) * 11)
      ..lineTo(shop.dx + math.cos(back2) * 11, shop.dy + math.sin(back2) * 11)
      ..close();
    canvas.drawPath(arrow, Paint()..color = AppColors.neon);
    canvas.drawCircle(
        shop, 14, Paint()..color = AppColors.neon.withValues(alpha: 0.22));
  }

  @override
  bool shouldRepaint(covariant _BearingPainter old) => old.bearing != bearing;
}
