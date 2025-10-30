import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:mytravaly/features/hotel/data/datasources/register_device_api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterDeviceRepository {
  final RegisterDeviceApiService _apiService = RegisterDeviceApiService();

  Future<String?> registerDevice() async {
    final data = {
      "action": "deviceRegister",
      "deviceRegister": {
        "deviceModel": "RMX3521",
        "deviceFingerprint":
            "realme/RMX3521/RE54E2L1:13/RKQ1.211119.001/S.f1bb32-7f7fa_1:user/release-keys",
        "deviceBrand": "realme",
        "deviceId": "RE54E2L1",
        "deviceName": "RMX3521_11_C.10",
        "deviceManufacturer": "realme",
        "deviceProduct": "RMX3521",
        "deviceSerialNumber": "unknown"
      }
    };

    try {
      final response =
          await _apiService.dio.post('', data: data); // endpoint is base url

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = response.data['data']['visitorToken'];
        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('visitorToken', token);
        }
        return token;
      } else {
        throw Exception('Failed to register device');
      }
    } on DioException catch (e) {
      log('Error: ${e.response?.data ?? e.message}');
      return null;
    }
  }
}
