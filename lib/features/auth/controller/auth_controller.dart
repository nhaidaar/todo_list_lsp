import 'package:get/get.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../app/routes/app_routes.dart';

class AuthController extends GetxController {
  final UserRepository userRepository = Get.find<UserRepository>();

  final usernameController = ''.obs;
  final passwordController = ''.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  Rx<User?> currentUser = Rx<User?>(null);

  Future<void> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      errorMessage.value = 'Username dan password harus diisi';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final user = await userRepository.login(username, password);

      if (user != null) {
        currentUser.value = user;
        Get.offAllNamed(AppRoutes.beranda);
      } else {
        errorMessage.value = 'Username atau password salah';
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }
}
