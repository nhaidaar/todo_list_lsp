import 'package:get/get.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../features/auth/controller/auth_controller.dart';

class SettingsController extends GetxController {
  final UserRepository userRepository = Get.find<UserRepository>();

  final currentPasswordController = ''.obs;
  final newPasswordController = ''.obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  Future<void> changePassword() async {
    if (currentPasswordController.value.isEmpty || newPasswordController.value.isEmpty) {
      Get.snackbar('Error', 'Semua field harus diisi');
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final authController = Get.find<AuthController>();
      final userId = authController.currentUser.value?.id;

      if (userId == null) {
        Get.snackbar('Error', 'User tidak ditemukan');
        return;
      }

      final success = await userRepository.updatePassword(
        userId,
        currentPasswordController.value,
        newPasswordController.value,
      );

      if (success) {
        currentPasswordController.value = '';
        newPasswordController.value = '';
        Get.snackbar('Sukses', 'Password berhasil diubah');
      } else {
        Get.snackbar('Error', 'Password saat ini salah');
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengubah password: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
