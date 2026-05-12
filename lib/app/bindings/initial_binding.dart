import 'package:get/get.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/task_repository.dart';
import '../../features/auth/controller/auth_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => UserRepository(), fenix: true);
    Get.lazyPut(() => TaskRepository(), fenix: true);
    Get.put(AuthController(), permanent: true);
  }
}
