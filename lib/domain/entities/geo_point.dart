import 'dart:math' as math;

/// A point on the map, in decimal degrees.
class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);

  /// Parses the latitude and longitude the API sends as text. Returns null
  /// when either is missing, not a number, or out of range.
  static GeoPoint? tryParse(String? lat, String? lng) {
    final la = double.tryParse(lat?.trim() ?? '');
    final lo = double.tryParse(lng?.trim() ?? '');
    if (la == null || lo == null) return null;
    if (la.abs() > 90 || lo.abs() > 180 || (la == 0 && lo == 0)) return null;
    return GeoPoint(la, lo);
  }

  /// Great-circle distance to [other], in kilometres (haversine).
  double distanceKmTo(GeoPoint other) {
    const earthRadiusKm = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(other.latitude - latitude);
    final dLng = rad(other.longitude - longitude);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(latitude)) *
            math.cos(rad(other.latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}
