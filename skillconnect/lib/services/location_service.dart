import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';

class LocationResult {
  final String address;
  final double latitude;
  final double longitude;

  LocationResult({
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}

class LocationService {
  /// Fetches current GPS coordinates and reverse geocodes them to a string address.
  /// Throws an exception if permissions are denied or GPS is disabled.
  static Future<LocationResult?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    try {
      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Reverse geocode
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String addressString = 'Unknown location';
      if (placemarks.isNotEmpty) {
        final pm = placemarks.first;
        // Build a readable address
        final parts = [
          if (pm.name != null && pm.name != pm.street) pm.name,
          pm.street,
          pm.subLocality,
          pm.locality,
          pm.administrativeArea,
          pm.postalCode,
        ].where((p) => p != null && p.isNotEmpty).toList();
        
        addressString = parts.join(', ');
      }

      return LocationResult(
        address: addressString,
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (e) {
      debugPrint('Error fetching location: $e');
      rethrow;
    }
  }
}
