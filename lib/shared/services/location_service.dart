import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get/get.dart';

class LocationService extends GetxService {
  Future<LocationService> init() async => this;

  Future<Map<String, dynamic>?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }
      if (permission == LocationPermission.deniedForever) return null;

      final position = await Geolocator.getCurrentPosition(
        // Position approximative (quelques centaines de mètres) : elle suffit
        // pour les horaires de prière et la Qibla, et protège la vie privée.
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      String city = 'Ma position'.tr;
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          city = placemarks.first.locality ??
              placemarks.first.subAdministrativeArea ??
              'Ma position'.tr;
        }
      } catch (_) {}

      return {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'city': city,
      };
    } catch (e) {
      return null;
    }
  }

  /// Recherche une ville saisie manuellement (quand le GPS est indisponible).
  Future<Map<String, dynamic>?> searchCity(String query) async {
    try {
      final results = await locationFromAddress(query);
      if (results.isEmpty) return null;
      final r = results.first;
      return {
        'latitude': r.latitude,
        'longitude': r.longitude,
        'city': query.trim(),
      };
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }
}
