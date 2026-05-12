import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../auth/controller/auth_controller.dart';
import '../controller/home_controller.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        centerTitle: false,
        automaticallyImplyLeading: false,
        // actions: [
        //   IconButton(
        //     onPressed: () => _showLogoutDialog(authController),
        //     icon: HugeIcon(icon: HugeIcons.strokeRoundedLogout01),
        //   ),
        // ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => controller.refreshStats(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Row(
                children: [
                  Text(
                    'Halo, ${authController.currentUser.value?.username ?? 'User'}! ',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text('👋', style: TextStyle(fontSize: 24)),
                ],
              ),
              Text(formatDateWithDay(DateTime.now()), style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 20),

              // Stats cards
              Row(
                children: [
                  Expanded(child: _buildStatCard('TUGAS SELESAI', controller.completedCount, AppTheme.primaryColor)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStatCard('BELUM SELESAI', controller.pendingCount, AppTheme.orangeColor)),
                ],
              ),

              const SizedBox(height: 20),

              // Weekly chart
              _buildWeeklyChart(controller),

              const SizedBox(height: 20),

              // Menu
              Row(
                children: [
                  Expanded(
                    child: _buildNavCard(
                      'Tambah Tugas Penting',
                      HugeIcons.strokeRoundedAdd01,
                      AppTheme.accentColor,
                      () => Get.toNamed(AppRoutes.tambahTugas, arguments: {'priority': true}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildNavCard(
                      'Tambah Tugas Biasa',
                      HugeIcons.strokeRoundedAdd01,
                      AppTheme.primaryColor,
                      () => Get.toNamed(AppRoutes.tambahTugas, arguments: {'priority': false}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildNavCard(
                      'Daftar Tugas',
                      HugeIcons.strokeRoundedTask01,
                      const Color(0xFF3498DB),
                      () => Get.toNamed(AppRoutes.daftarTugas),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildNavCard(
                      'Pengaturan',
                      HugeIcons.strokeRoundedSettings01,
                      const Color(0xFF3498DB),
                      () => Get.toNamed(AppRoutes.pengaturan),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, RxInt value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Text(
              value.value.toString(),
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(HomeController controller) {
    final days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TUGAS SELESAI MINGGU INI',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: Obx(() {
              RxMap<int, int> data = controller.weeklyData;
              return BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 10,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < days.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(days[index], style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(7, (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: (data[index] ?? 0).toDouble(),
                          color: AppTheme.primaryColor,
                          width: 24,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildNavCard(String title, dynamic icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
              child: Center(
                child: HugeIcon(icon: icon, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  // void _showLogoutDialog(AuthController controller) {
  //   Get.dialog(
  //     AlertDialog(
  //       title: const Text('Logout'),
  //       content: Text('Apakah Anda yakin ingin logout?'),
  //       actions: [
  //         TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
  //         TextButton(
  //           onPressed: () {
  //             controller.logout();
  //             Get.back();
  //           },
  //           child: const Text('Logout', style: TextStyle(color: Colors.red)),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
