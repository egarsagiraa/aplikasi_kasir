
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_controller.dart';
import '../widgets/home_dialogs.dart';

class HistoryPage extends StatelessWidget {
  final controller = Get.find<HomeController>();

  static const _primary = Color(0xFF1E3A8A);
  static const _danger = Color(0xFFEF4444);

  HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.transactions.isEmpty) {
        return const Center(child: Text('Belum ada riwayat transaksi.'));
      }
      return ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: controller.transactions.length,
        itemBuilder: (context, i) {
          final trx = controller.transactions[i];
          final isVoid = trx.status == 'VOID';
          return Card(
            color: isVoid ? Colors.grey.shade100 : Colors.white,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: (isVoid ? Colors.grey : _primary)
                    .withValues(alpha: 0.12),
                child: Icon(
                  isVoid ? Icons.block : Icons.receipt_long_rounded,
                  color: isVoid ? Colors.grey : _primary,
                ),
              ),
              title: Text('${trx.id} (${trx.method}) • ${trx.status}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${trx.date}\nTotal: Rp ${trx.total}'),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                      icon: const Icon(Icons.visibility_outlined,
                          color: _primary),
                      onPressed: () => HomeDialogs.showReceiptDialog(trx)),
                  if (controller.isOwner && !isVoid)
                    IconButton(
                      icon: const Icon(Icons.cancel_outlined, color: _danger),
                      tooltip: 'Void / Refund',
                      onPressed: () => controller.voidTransaction(trx.id),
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