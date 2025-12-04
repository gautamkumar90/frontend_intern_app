import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';

class LoggedInPage extends StatelessWidget {
  final AuthController _auth = Get.find();

  LoggedInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = _auth.user.value;
      return Scaffold(
        appBar: AppBar(title: const Text('Logged In')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('UID: ${user?.uid ?? '-'}'),
              const SizedBox(height: 8),
              Text('Phone: ${user?.phoneNumber ?? '-'}'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => _auth.signOut(),
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ),
      );
    });
  }
}
