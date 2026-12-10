import 'package:geolocator/geolocator.dart';

import '../../../core/app_exception.dart';

typedef Coordinates = ({double latitude, double longitude});

abstract interface class LocationService {
  /// Asks for permission if needed.
  Future<Coordinates> current();
}

class DeviceLocationService implements LocationService {
  const DeviceLocationService();

  @override
  Future<Coordinates> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const AppException(AppError.locationDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const AppException(AppError.locationDenied);
    }

    try {
      // A city is all that is needed, so low accuracy is enough.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } catch (_) {
      throw const AppException(AppError.timeout);
    }
  }
}
