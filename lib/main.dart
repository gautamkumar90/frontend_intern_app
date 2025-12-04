import 'package:cargopro/bindings/initial_bindings.dart';
import 'package:cargopro/views/objects/objects_list_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // if you used flutterfire configure
import 'controllers/auth_controller.dart';
import 'views/auth/login_page.dart';
import 'views/auth/otp_page.dart';
import 'views/auth/logged_in_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Put controller before runApp so pages can find it
  Get.put(AuthController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: InitialBinding(),
      title: 'OTP Demo',
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => LoginPage()),
        GetPage(name: '/otp', page: () => OtpPage()),
        GetPage(name: '/loggedin', page: () => LoggedInPage()),
        GetPage(name: '/objects', page: () => const ObjectsListPage()),
      ],
    );
  }
}
