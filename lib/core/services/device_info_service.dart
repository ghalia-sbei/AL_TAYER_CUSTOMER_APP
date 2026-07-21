import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class DeviceInfoService {
  DeviceInfoService(this._secureStorage);

  static const _deviceUidKey = 'device_uid';

  final FlutterSecureStorage _secureStorage;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  Future<String> getDeviceUid() async {
    final existingUid = await _secureStorage.read(key: _deviceUidKey);
    if (existingUid != null && existingUid.isNotEmpty) {
      return existingUid;
    }

    const uuid = Uuid();
    final generatedUid = uuid.v4();
    await _secureStorage.write(key: _deviceUidKey, value: generatedUid);
    return generatedUid;
  }

  Future<String> getPlatform() async {
    return 'android';
  }

  Future<String?> getDeviceName() async {
    final androidInfo = await _deviceInfo.androidInfo;
    return androidInfo.model;
  }
}
