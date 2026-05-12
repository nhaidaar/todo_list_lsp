import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../../data/models/task.dart';
import '../controller/task_controller.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';

class DaftarTugasPage extends StatelessWidget {
  const DaftarTugasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TaskController>();
    controller.loadTasks();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        leading: IconButton(
          icon: const HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft01, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.tasks.isEmpty) {
          return const Center(
            child: Text('Belum ada tugas', style: TextStyle(fontSize: 16, color: Colors.grey)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.tasks.length,
          itemBuilder: (context, index) {
            final task = controller.tasks[index];
            return _buildTaskCard(task, controller);
          },
        );
      }),
    );
  }

  Widget _buildTaskCard(Task task, TaskController controller) {
    final accentColor = task.priority ? AppTheme.accentColor : AppTheme.primaryColor;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Checkbox(
          value: task.isCompleted,
          activeColor: AppTheme.primaryColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          onChanged: (_) => controller.toggleCompletion(task),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted ? Colors.grey : Colors.black,
          ),
        ),
        subtitle: Text(
          '${formatDateShort(task.dueDate)} - ${task.priority ? "Penting" : "Biasa"}',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: HugeIcon(icon: HugeIcons.strokeRoundedPencilEdit01, color: accentColor),
              onPressed: () {
                controller.setEditMode(task);
                Get.toNamed(AppRoutes.tambahTugas, arguments: {'priority': task.priority});
              },
            ),
            IconButton(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedDelete02, color: Colors.red),
              onPressed: () => _showDeleteDialog(task, controller),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(Task task, TaskController controller) {
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Tugas'),
        content: Text('Apakah Anda yakin ingin menghapus "${task.title}"?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              controller.deleteTask(task.id!);
              Get.back();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
