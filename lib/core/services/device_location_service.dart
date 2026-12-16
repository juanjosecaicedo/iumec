import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/geo_point.dart';

/// What happened when asking for location.
enum LocationAccess { granted, denied, deniedForever, serviceOff }

/// Reads the device's position for screens that sort or show things by
/// distance. Every method returns null instead of throwing: location is
/// always optional in the app.
@lazySingleton
class DeviceLocationService {
  /// The position, only if the member already allowed it. Never shows the
  /// permission prompt, so screens can call it when they open.
  Future<GeoPoint?> currentIfAllowed() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final permission = await Geolocator.checkPermission();
      if (!_granted(permission)) return null;
      return await _read();
    } catch (e) {
      debugPrint('[DeviceLocation] $e');
      return null;
    }
  }

  /// The position, asking for permission when needed. Call it only after the
  /// member asked for something that needs it.
  Future<GeoPoint?> request() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (!_granted(permission)) return null;
      return await _read();
    } catch (e) {
      debugPrint('[DeviceLocation] $e');
      return null;
    }
  }

  /// Whether the member already allowed location, without asking.
  Future<bool> isAllowed() async {
    try {
      return _granted(await Geolocator.checkPermission());
    } catch (_) {
      return false;
    }
  }

  /// Shows the permission prompt if it can still be shown and says how it
  /// went, without reading the position.
  Future<LocationAccess> requestAccess() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return LocationAccess.deniedForever;
      }
      if (!_granted(permission)) return LocationAccess.denied;
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationAccess.serviceOff;
      }
      return LocationAccess.granted;
    } catch (e) {
      debugPrint('[DeviceLocation] $e');
      return LocationAccess.denied;
    }
  }

  /// Opens the phone's settings: the location switch when that is what is
  /// off, otherwise this app's permissions.
  Future<void> openSettings({bool locationService = false}) async {
    try {
      locationService
          ? await Geolocator.openLocationSettings()
          : await Geolocator.openAppSettings();
    } catch (e) {
      debugPrint('[DeviceLocation] $e');
    }
  }

  bool _granted(LocationPermission p) =>
      p == LocationPermission.whileInUse || p == LocationPermission.always;

  Future<GeoPoint> _read() async {
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return GeoPoint(pos.latitude, pos.longitude);
  }
}
