import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_controller.dart';

class LogPage extends StatelessWidget {
  final controller = Get.find<HomeController>();

  static const _primary = Color(0xFF1E3A8A);
  static const _danger = Color(0xFFEF4444);

  LogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
      children: [
        if (controller.isOwner && controller.activityLogs.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 8, top: 4),
              child: TextButton.icon(
                icon: const Icon(Icons.delete_sweep, color: _danger),
                label: const Text('Hapus Semua Log',
                    style: TextStyle(color: _danger)),
                onPressed: controller.clearAllLogs,
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: controller.activityLogs.length,
            itemBuilder: (context, i) {
              final log = controller.activityLogs[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _primary.withValues(alpha: 0.1),
                    child:
                    const Icon(Icons.history_rounded, color: _primary),
                  ),
                  title: Text(log.action,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${log.user} (${log.role.toUpperCase()})\n${log.detail}\n${log.timestamp}'),
                  isThreeLine: true,
                  trailing: controller.isOwner
                      ? IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: _danger),
                    onPressed: () => controller.deleteLog(log.id),
                  )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    ));
  }
}
