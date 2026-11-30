import 'package:geolocator/geolocator.dart';

class LocationService {
  static Future<Position?> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return null;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  static double calculateDistance({
    required double buyerLatitude,
    required double buyerLongitude,
    required double sellerLatitude,
    required double sellerLongitude,
  }) {
    return Geolocator.distanceBetween(
          buyerLatitude,
          buyerLongitude,
          sellerLatitude,
          sellerLongitude,
        ) /
        1000;
  }

  static String estimateDelivery(double distanceInKm) {
    if (distanceInKm <= 5) {
      return '1–2 hari';
    }

    if (distanceInKm <= 15) {
      return '2–3 hari';
    }

    if (distanceInKm <= 30) {
      return '3–4 hari';
    }

    return '4–7 hari';
  }
}