import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_controller.dart';
import '../widgets/home_dialogs.dart';

class CashierPage extends StatelessWidget {
  final controller = Get.find<HomeController>();

  static const _primary = Color(0xFF1E3A8A);
  static const _danger = Color(0xFFEF4444);

  CashierPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.isOwner) {
        return const Center(
          child: Text('Hanya Owner yang dapat mengakses halaman ini.'),
        );
      }
      if (controller.cashiers.isEmpty) {
        return const Center(
          child: Text('Belum ada akun kasir yang terdaftar.'),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: controller.cashiers.length,
        itemBuilder: (context, i) {
          final c = controller.cashiers[i];
          final username = c['username'].toString();
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _primary.withValues(alpha: 0.12),
                child: const Icon(Icons.person_outline, color: _primary),
              ),
              title: Text(
                username,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Role: KASIR'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.lock_reset_rounded, color: _primary),
                    tooltip: 'Ganti Password Kasir',
                    onPressed: () => HomeDialogs.showResetCashierPasswordDialog(
                        controller, username),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: _danger),
                    tooltip: 'Hapus Kasir',
                    onPressed: () {
                      Get.defaultDialog(
                        title: 'Hapus Kasir',
                        middleText:
                        'Yakin ingin menghapus akun kasir "$username"?',
                        textConfirm: 'Hapus',
                        textCancel: 'Batal',
                        buttonColor: _danger,
                        confirmTextColor: Colors.white,
                        onConfirm: () {
                          controller.deleteCashier(username);
                          Get.back();
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}