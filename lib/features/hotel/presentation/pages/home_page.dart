import 'package:flutter/material.dart';
import 'package:mytravaly/features/auth/domain/entities/user_entity.dart';

class HomePage extends StatelessWidget {
  final UserEntity user;
  const HomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Welcome ${user.name}')),
      body: Center(child: Text('Logged in as: ${user.email}')),
    );
  }
}
