import 'package:get/get.dart';
import '../camera/camera_view.dart';

class HomeController extends GetxController {
  void startTracking() {
    Get.toNamed('/camera');
  }
}
