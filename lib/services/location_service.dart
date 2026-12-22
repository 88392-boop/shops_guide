import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LatLng {
  final double lat;
  final double lng;
  const LatLng(this.lat, this.lng);
}

/// موقع الجهاز (لو المستخدم سمح) + حسابات المسافة والوقت التقديري.
///
/// ملاحظة صريحة: الإحداثيات المخزّنة لكل محل تقريبية (اتجابت من العنوان)،
/// فالمسافة خط مباشر مش مسار سواقة حقيقي، والوقت تقدير على متوسط سرعة داخل البلد.
class LocationService {
  LocationService._();

  /// آخر موقع معروف للجهاز، أو null لو مفيش إذن/خدمة.
  static final ValueNotifier<LatLng?> device = ValueNotifier<LatLng?>(null);

  static bool _requested = false;

  /// متوسط سرعة تقديري داخل المنطقة (كم/ساعة) لحساب الوقت المتوقع.
  static const double citySpeedKmh = 22;

  static Future<void> ensurePosition() async {
    if (_requested) {
      return;
    }
    _requested = true;
    try {
      final bool serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
      device.value = LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      // مفيش صلاحية أو المنصة مش مدعومة: نسيب القيمة null وبنشرحها في الواجهة.
    }
  }

  static double distanceKm(LatLng a, LatLng b) {
    const double r = 6371;
    final double dLat = _rad(b.lat - a.lat);
    final double dLng = _rad(b.lng - a.lng);
    final double h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(a.lat)) *
            math.cos(_rad(b.lat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return 2 * r * math.asin(math.min(1, math.sqrt(h)));
  }

  static double _rad(double deg) => deg * math.pi / 180;

  /// وقت متوقع بالدقايق (تقريبي).
  static int estimatedMinutes(double km) {
    final double minutes = km / citySpeedKmh * 60;
    return math.max(2, minutes.round());
  }

  static String formatDistance(double km) {
    if (km < 1) {
      return '${(km * 1000).round()} م';
    }
    return '${km.toStringAsFixed(1)} كم';
  }

  static String formatMinutes(int minutes) {
    if (minutes < 60) {
      return '~$minutes دقيقة';
    }
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    return m == 0 ? '~$h ساعة' : '~$h س $m د';
  }
}
