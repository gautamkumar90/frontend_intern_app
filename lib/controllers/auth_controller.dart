import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:get/get.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Observables
  final Rxn<User> user = Rxn<User>();
  final RxBool isLoading = false.obs;

  // For mobile verification
  String? _verificationId;

  // For web confirmation
  ConfirmationResult? _confirmationResult;

  @override
  void onInit() {
    super.onInit();
    user.bindStream(_auth.authStateChanges());
  }

  /// Sends OTP to [phone] (E.164 recommended, e.g. +11234567890)
  Future<void> sendOtp(String phone) async {
    try {
      isLoading.value = true;
      if (kIsWeb) {
        // On web, signInWithPhoneNumber returns a ConfirmationResult
        _confirmationResult = await _auth.signInWithPhoneNumber(phone);
        // Navigate to OTP screen
        Get.toNamed('/otp');
      } else {
        // Mobile: verification code sent via callbacks
        await _auth.verifyPhoneNumber(
          phoneNumber: phone,
          verificationCompleted: (PhoneAuthCredential credential) async {
            // Android auto-retrieval (instant verification)
            try {
              await _auth.signInWithCredential(credential);
              Get.offAllNamed('/loggedin');
            } catch (e) {
              Get.snackbar('Sign-in failed', e.toString());
            }
          },
          verificationFailed: (FirebaseAuthException e) {
            Get.snackbar('Verification failed', e.message ?? e.code);
          },
          codeSent: (String verificationId, int? resendToken) {
            _verificationId = verificationId;
            Get.toNamed('/otp');
          },
          codeAutoRetrievalTimeout: (String verificationId) {
            _verificationId = verificationId;
          },
        );
      }
    } catch (e, st) {
      debugPrint('sendOtp error: $e\n$st');
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Verifies the OTP [smsCode] that user entered.
  Future<void> verifyOtp(String smsCode) async {
    try {
      isLoading.value = true;
      if (kIsWeb) {
        if (_confirmationResult == null) {
          Get.snackbar('Error', 'No confirmation result. Please resend OTP.');
          return;
        }
        final userCredential = await _confirmationResult!.confirm(smsCode);
        if (userCredential.user != null) {
          Get.offAllNamed('/objects');
        }
      } else {
        if (_verificationId == null) {
          Get.snackbar('Error', 'No verification ID. Please resend OTP.');
          return;
        }
        final credential = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: smsCode,
        );
        final userCredential = await _auth.signInWithCredential(credential);
        if (userCredential.user != null) {
          Get.offAllNamed('/objects');
        }
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Verification failed', e.message ?? e.code);
    } catch (e, st) {
      debugPrint('verifyOtp error: $e\n$st');
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    // Reset any stored verification state
    _verificationId = null;
    _confirmationResult = null;
    Get.offAllNamed('/login');
  }
}
