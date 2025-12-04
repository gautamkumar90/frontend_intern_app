import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';

class OtpPage extends StatelessWidget {
  final _codeCtrl = TextEditingController();
  final AuthController _auth = Get.find();

  OtpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter OTP')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Enter the 6-digit code you received'),
            const SizedBox(height: 12),
            TextField(
              controller: _codeCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'OTP',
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
                          final code = _codeCtrl.text.trim();
                          if (code.isEmpty) {
                            Get.snackbar('Validation', 'Enter OTP code');
                            return;
                          }
                          _auth.verifyOtp(code);
                        },
                        child: const Text('Verify OTP'),
                      ),
                    );
            }),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                Get.back(); // return to login to resend
              },
              child: const Text('Resend / Edit phone number'),
            ),
          ],
        ),
      ),
    );
  }
}
