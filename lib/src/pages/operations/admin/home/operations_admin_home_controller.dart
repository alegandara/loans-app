import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class OperationsAdminHomeController extends GetxController {
  RxInt indexTab = 0.obs;

  void changeTab(int index) {
    indexTab.value = index;
  }

  void logout() {
    GetStorage().remove('_token');
    GetStorage().remove('user');
    GetStorage().remove('_user_name');
    GetStorage().remove('_user_lastname');
    GetStorage().remove('_messenger_id');
    Get.offAllNamed('/');
  }
}
