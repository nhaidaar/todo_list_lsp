import 'package:get/get.dart';
import '../../../data/models/task.dart';
import '../../../data/repositories/task_repository.dart';
import '../../home/controller/home_controller.dart';

class TaskController extends GetxController {
  final TaskRepository _taskRepository = Get.find<TaskRepository>();

  final tasks = <Task>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  // Form controllers
  final titleController = ''.obs;
  final descriptionController = ''.obs;
  final selectedDate = Rx<DateTime?>(null);

  // Edit mode
  final isEditMode = false.obs;
  final editingTaskId = Rx<int?>(null);

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  Future<void> loadTasks() async {
    isLoading.value = true;
    try {
      tasks.value = await _taskRepository.getAllTasks();
    } catch (e) {
      errorMessage.value = 'Gagal memuat tugas: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createTask(bool priority) async {
    if (titleController.value.isEmpty) {
      Get.snackbar('Error', 'Judul tugas harus diisi');
      return;
    }

    if (selectedDate.value == null) {
      Get.snackbar('Error', 'Tanggal jatuh tempo harus dipilih');
      return;
    }

    isLoading.value = true;
    try {
      final now = DateTime.now();
      final task = Task(
        title: titleController.value,
        description: descriptionController.value.isEmpty
            ? null
            : descriptionController.value,
        priority: priority,
        dueDate: selectedDate.value!,
        createdAt: now,
        updatedAt: now,
      );

      await _taskRepository.createTask(task);
      _refreshHomeStats();
      clearForm();
      Get.back();
      Get.snackbar('Sukses', 'Tugas berhasil ditambahkan');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan tugas: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateTask(int id, bool priority) async {
    if (titleController.value.isEmpty) {
      Get.snackbar('Error', 'Judul tugas harus diisi');
      return;
    }

    if (selectedDate.value == null) {
      Get.snackbar('Error', 'Tanggal jatuh tempo harus dipilih');
      return;
    }

    isLoading.value = true;
    try {
      final existingTask = await _taskRepository.getTaskById(id);
      if (existingTask == null) {
        Get.snackbar('Error', 'Tugas tidak ditemukan');
        return;
      }

      final updatedTask = existingTask.copyWith(
        title: titleController.value,
        description: descriptionController.value.isEmpty
            ? null
            : descriptionController.value,
        priority: priority,
        dueDate: selectedDate.value!,
        updatedAt: DateTime.now(),
      );

      await _taskRepository.updateTask(updatedTask);
      _refreshHomeStats();
      clearForm();
      Get.back();
      Get.snackbar('Sukses', 'Tugas berhasil diperbarui');
      loadTasks();
    } catch (e) {
      Get.snackbar('Error', 'Gagal memperbarui tugas: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _taskRepository.deleteTask(id);
      _refreshHomeStats();
      loadTasks();
      Get.snackbar('Sukses', 'Tugas berhasil dihapus');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus tugas: $e');
    }
  }

  Future<void> toggleCompletion(Task task) async {
    try {
      await _taskRepository.toggleTaskCompletion(task.id!, !task.isCompleted);
      _refreshHomeStats();
      loadTasks();
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengubah status tugas: $e');
    }
  }

  void setEditMode(Task task) {
    isEditMode.value = true;
    editingTaskId.value = task.id;
    titleController.value = task.title;
    descriptionController.value = task.description ?? '';
    selectedDate.value = task.dueDate;
  }

  void clearForm() {
    isEditMode.value = false;
    editingTaskId.value = null;
    titleController.value = '';
    descriptionController.value = '';
    selectedDate.value = null;
  }

  void _refreshHomeStats() {
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().refreshStats();
    }
  }
}
