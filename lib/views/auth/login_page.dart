import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controllers/auth_controller.dart';

class LoginPage extends StatelessWidget {
  final _phoneCtrl = TextEditingController();
  final AuthController _auth = Get.find();

  LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Phone Sign In')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Enter phone number in E.164 format (e.g. +11234567890)',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone',
                hintText: '+11234567890',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              return _auth.isLoading.value
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          final phone = _phoneCtrl.text.trim();
                          if (phone.isEmpty) {
                            Get.snackbar('Validation', 'Enter phone number');
                            return;
                          }
                          _auth.sendOtp(phone);
                        },
                        child: const Text('Send OTP'),
                      ),
                    );
            }),
            const SizedBox(height: 16),
            const Text(
              'If you are testing, add Firebase test numbers (console) and use the static code.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
