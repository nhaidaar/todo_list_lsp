import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import '../controller/task_controller.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';

class TambahTugasPage extends StatefulWidget {
  const TambahTugasPage({super.key});

  @override
  State<TambahTugasPage> createState() => _TambahTugasPageState();
}

class _TambahTugasPageState extends State<TambahTugasPage> {
  late final TaskController _taskController;
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final bool isPriority;

  @override
  void initState() {
    super.initState();
    _taskController = Get.find<TaskController>();

    final args = Get.arguments as Map<String, dynamic>?;
    isPriority = args?['priority'] ?? false;

    _titleController = TextEditingController(text: _taskController.titleController.value);
    _descriptionController = TextEditingController(text: _taskController.descriptionController.value);

    _titleController.addListener(() {
      _taskController.titleController.value = _titleController.text;
    });
    _descriptionController.addListener(() {
      _taskController.descriptionController.value = _descriptionController.text;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _taskController.selectedDate.value ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      _taskController.selectedDate.value = picked;
    }
  }

  void _saveTask() {
    if (_taskController.isEditMode.value) {
      _taskController.updateTask(_taskController.editingTaskId.value!, isPriority);
    } else {
      _taskController.createTask(isPriority);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = isPriority ? AppTheme.accentColor : AppTheme.primaryColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: accentColor,
        title: Text(
          _taskController.isEditMode.value
              ? 'Edit Tugas ${isPriority ? "Penting" : "Biasa"}'
              : 'Tambah Tugas ${isPriority ? "Penting" : "Biasa"}',
        ),
        leading: IconButton(
          icon: const HugeIcon(icon: HugeIcons.strokeRoundedArrowLeft01, color: Colors.white),
          onPressed: () {
            _taskController.clearForm();
            Get.back();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Priority badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(20)),
              child: Text(
                isPriority ? 'PENTING' : 'BIASA',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),

            // Date picker
            Text(
              'TANGGAL JATUH TEMPO',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Obx(
              () => GestureDetector(
                onTap: _selectDate,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      HugeIcon(icon: HugeIcons.strokeRoundedCalendar03, color: Colors.grey.shade600, size: 20),
                      const SizedBox(width: 12),
                      Text(
                        _taskController.selectedDate.value != null
                            ? formatDate(_taskController.selectedDate.value!)
                            : 'Pilih tanggal',
                        style: TextStyle(
                          color: _taskController.selectedDate.value != null ? Colors.black : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title field
            Text(
              'JUDUL TUGAS',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: isPriority ? 'Contoh: Submit laporan' : 'Contoh: Beli buah',
                hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
              ),
            ),
            const SizedBox(height: 20),

            // Description field
            Text(
              'DESKRIPSI',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Jelaskan tugas...',
                alignLabelWithHint: true,
                hintStyle: TextStyle(color: Colors.black38, fontSize: 14),
              ),
            ),
            const SizedBox(height: 32),

            // Save button
            Obx(
              () => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: accentColor),
                  onPressed: _taskController.isLoading.value ? null : _saveTask,
                  child: _taskController.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('SIMPAN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
