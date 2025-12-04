import 'package:get/get.dart';
import 'package:cargopro/services/api_services.dart';
import 'package:cargopro/controllers/auth_controller.dart';
import 'package:cargopro/controllers/objects_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiService>(ApiService(), permanent: true);
    Get.put<ObjectsController>(ObjectsController(Get.find<ApiService>()), permanent: true);
    Get.put<AuthController>(AuthController(), permanent: true);
  }
}

