import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DeviceLocationService {
  DeviceLocationService._();

  static const _channel = MethodChannel(
    'com.example.al_tayer_customer_app/location',
  );

  static Future<LatLng?> getCurrentPosition() async {
    try {
      final result = await _channel.invokeMethod<Map<Object?, Object?>>(
        'getCurrentPosition',
      );
      if (result == null) return null;

      final latitude = (result['latitude'] as num?)?.toDouble();
      final longitude = (result['longitude'] as num?)?.toDouble();
      if (latitude == null || longitude == null) return null;

      return LatLng(latitude, longitude);
    } on PlatformException {
      return null;
    }
  }
}
