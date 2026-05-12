import 'package:get/get.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/home/presentation/beranda_page.dart';
import '../../features/home/controller/home_controller.dart';
import '../../features/task/presentation/tambah_tugas_page.dart';
import '../../features/task/presentation/daftar_tugas_page.dart';
import '../../features/task/controller/task_controller.dart';
import '../../features/settings/presentation/pengaturan_page.dart';
import '../../features/settings/controller/settings_controller.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: AppRoutes.beranda,
      page: () => const BerandaPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => HomeController());
      }),
    ),
    GetPage(
      name: AppRoutes.tambahTugas,
      page: () => const TambahTugasPage(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<TaskController>()) {
          Get.lazyPut(() => TaskController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.daftarTugas,
      page: () => const DaftarTugasPage(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<TaskController>()) {
          Get.lazyPut(() => TaskController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.pengaturan,
      page: () => const PengaturanPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SettingsController());
      }),
    ),
  ];
}
