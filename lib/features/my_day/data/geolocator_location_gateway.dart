// SPDX-License-Identifier: EUPL-1.2

import 'package:geolocator/geolocator.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';

/// Production [LocationGateway] backed by `package:geolocator`.
final class GeolocatorLocationGateway implements LocationGateway {
  const GeolocatorLocationGateway();

  @override
  Future<LocationResult> getCurrentPosition({
    bool requestPermission = false,
  }) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationServiceDisabled();
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (!requestPermission) {
          return const LocationPermissionNotDetermined();
        }
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationPermissionDenied();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationPermissionDenied(permanentlyDenied: true);
      }

      if (permission == LocationPermission.unableToDetermine) {
        return const LocationPermissionNotDetermined();
      }

      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 10),
          ),
        );
        return LocationSuccess(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } catch (_) {
        final lastKnown = await Geolocator.getLastKnownPosition();
        if (lastKnown != null) {
          return LocationSuccess(
            latitude: lastKnown.latitude,
            longitude: lastKnown.longitude,
          );
        }
        rethrow;
      }
    } catch (error) {
      return LocationError(error.toString());
    }
  }
}
