import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class DeviceLocationInfo {
  final double? distanceKm;
  final String? cityName;
  final double? latitude;
  final double? longitude;
  final bool isAuraZone;
  final String? errorMessage;
  final bool permissionDeniedForever;
  final bool locationServiceDisabled;

  const DeviceLocationInfo({
    this.distanceKm,
    this.cityName,
    this.latitude,
    this.longitude,
    this.isAuraZone = false,
    this.errorMessage,
    this.permissionDeniedForever = false,
    this.locationServiceDisabled = false,
  });
}

class LbsService {
  static final LbsService instance = LbsService._init();
  LbsService._init();

  // Arcanova Offline Mystic Sanctuary: Malioboro, Yogyakarta
  static const String sanctuaryName = "Arcanova Mystic Sanctuary Yogyakarta";
  static const String sanctuaryAddress = "Jl. Malioboro No. 56, Sosromenduran, Gedong Tengen, Kota Yogyakarta, D.I. Yogyakarta 55271";
  static const double malioboroLat = -7.792849;
  static const double malioboroLng = 110.365851;

  // Check and request location permission
  Future<bool> handleLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // Get current device position (fresh GPS fix first, fallback to last known position)
  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await handleLocationPermission();
      if (!hasPermission) return null;

      try {
        return await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          ),
        );
      } catch (_) {
        return await Geolocator.getLastKnownPosition();
      }
    } catch (_) {
      return null;
    }
  }

  /// Fetches real device GPS coordinates, exact distance to Malioboro Sanctuary,
  /// and reverse-geocoded city name in a single consistent reading.
  Future<DeviceLocationInfo> getDeviceLocationInfo() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const DeviceLocationInfo(
        locationServiceDisabled: true,
        errorMessage: "GPS perangkat tidak aktif. Aktifkan Lokasi (GPS) untuk menghitung jarak sebenarnya.",
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return const DeviceLocationInfo(
          errorMessage: "Izin lokasi ditolak. Izinkan akses lokasi agar jarak GPS perangkat dapat dihitung.",
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return const DeviceLocationInfo(
        permissionDeniedForever: true,
        errorMessage: "Izin lokasi ditolak permanen. Buka Pengaturan Aplikasi untuk mengaktifkan izin lokasi.",
      );
    }

    Position? pos;
    try {
      pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } catch (_) {
      pos = await Geolocator.getLastKnownPosition();
    }

    if (pos == null) {
      return const DeviceLocationInfo(
        errorMessage: "Sinyal GPS belum ditemukan. Pastikan GPS aktif dan coba muat ulang.",
      );
    }

    final meters = Geolocator.distanceBetween(
      pos.latitude,
      pos.longitude,
      malioboroLat,
      malioboroLng,
    );
    final distanceKm = double.parse((meters / 1000.0).toStringAsFixed(2));
    final cityName = await _reverseGeocode(pos.latitude, pos.longitude);

    return DeviceLocationInfo(
      distanceKm: distanceKm,
      cityName: cityName,
      latitude: pos.latitude,
      longitude: pos.longitude,
      isAuraZone: distanceKm <= 1.5,
    );
  }

  Future<String> _reverseGeocode(double lat, double lng) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng&zoom=12&addressdetails=1',
      );

      final response = await http.get(
        url,
        headers: {'User-Agent': 'ArcanovaTarotApp/1.0 (contact@arcanova.com)'},
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final addr = data['address'] as Map<String, dynamic>?;
        if (addr != null) {
          final city = addr['city'] ??
              addr['town'] ??
              addr['county'] ??
              addr['municipality'] ??
              addr['city_district'] ??
              addr['suburb'] ??
              addr['village'];
          final state = addr['state'] ?? addr['region'] ?? addr['province'] ?? addr['country'];
          if (city != null && state != null) {
            return "$city, $state";
          }
          if (city != null) return city.toString();
          if (state != null) return state.toString();
        }
      }
    } catch (_) {}

    return "GPS: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}";
  }

  // Calculate distance in kilometers to Malioboro Sanctuary
  Future<double?> getDistanceToSanctuaryKm() async {
    final info = await getDeviceLocationInfo();
    return info.distanceKm;
  }

  // Get User's City and Province using OpenStreetMap Nominatim Reverse Geocoding API
  Future<String?> getCurrentCityName() async {
    final info = await getDeviceLocationInfo();
    return info.cityName;
  }

  // Check if user is within the "Secret Astral Aura" radius (< 1.5 km)
  Future<bool> isWithinAuraDiscountZone() async {
    final distanceKm = await getDistanceToSanctuaryKm();
    if (distanceKm == null) return false;
    return distanceKm <= 1.5;
  }

  // Open Google Maps route to Malioboro Sanctuary
  Future<void> openSanctuaryInMaps() async {
    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$malioboroLat,$malioboroLng&travelmode=driving',
    );

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    }
  }

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();

  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
