import 'package:get/get.dart';
import '../../../data/repositories/task_repository.dart';

class HomeController extends GetxController {
  final TaskRepository taskRepository = Get.find<TaskRepository>();

  final completedCount = 0.obs;
  final pendingCount = 0.obs;
  final weeklyData = <int, int>{}.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  Future<void> loadStats() async {
    isLoading.value = true;
    try {
      completedCount.value = await taskRepository.getCompletedTasksCount();
      pendingCount.value = await taskRepository.getPendingTasksCount();
      weeklyData.value = await taskRepository.getWeeklyCompletedTasks();
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat statistik: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void refreshStats() {
    loadStats();
  }
}
