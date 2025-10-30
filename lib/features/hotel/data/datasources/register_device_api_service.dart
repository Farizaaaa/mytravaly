import 'package:dio/dio.dart';

class RegisterDeviceApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.mytravaly.com/public/v1/',
      headers: {
        'authtoken': '71523fdd8d26f585315b4233e39d9263',
      },
    ),
  );

  Dio get dio => _dio;
}
