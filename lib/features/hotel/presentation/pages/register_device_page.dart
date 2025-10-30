import 'package:flutter/material.dart';
import 'package:mytravaly/core/utils/token_storage.dart';
import 'package:mytravaly/features/auth/data/repositories/register_device_repository.dart';
import 'package:mytravaly/features/hotel/presentation/pages/popular_stays_page.dart';

class RegisterDevicePage extends StatefulWidget {
  const RegisterDevicePage({super.key});

  @override
  State<RegisterDevicePage> createState() => _RegisterDevicePageState();
}

class _RegisterDevicePageState extends State<RegisterDevicePage> {
  final RegisterDeviceRepository _deviceRepo = RegisterDeviceRepository();
  String? _visitorToken;
  bool _loading = false;

  Future<void> _registerDevice() async {
    setState(() => _loading = true);
    final token = await _deviceRepo.registerDevice();
    await TokenStorage.saveVisitorToken(token ?? "");
    setState(() {
      _loading = false;
      _visitorToken = token;
    });
    if (mounted) {
      if (_visitorToken != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => PopularStaysPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Device')),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: _registerDevice,
                    child: const Text('Register Device'),
                  ),
                  if (_visitorToken != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Visitor Token:\n$_visitorToken',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
