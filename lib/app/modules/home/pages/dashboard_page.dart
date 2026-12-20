import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_controller.dart';
import '../widgets/stat_card.dart';

class DashboardPage extends StatelessWidget {
  final controller = Get.find<HomeController>();

  static const _primary = Color(0xFF1E3A8A);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);
  static const _textDark = Color(0xFF0F172A);

  DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatCard(
                title: 'Total Omzet',
                value: 'Rp ${controller.totalOmzet}',
                icon: Icons.trending_up_rounded,
                color: _primary,
              ),
              StatCard(
                title: 'Transaksi Sukses',
                value: '${controller.totalPaidTransactions}',
                icon: Icons.check_circle_outline_rounded,
                color: _emerald,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 16, 8, 6),
            child: Text('Produk Terlaris',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textDark)),
          ),
          if (controller.topProducts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Text('Belum ada data penjualan.'),
            )
          else
            ...controller.topProducts.map((e) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.amber.withValues(alpha: 0.18),
                  child: const Icon(Icons.star_rounded,
                      color: Colors.amber),
                ),
                title: Text(e.key,
                    style:
                    const TextStyle(fontWeight: FontWeight.w600)),
                trailing: Text('${e.value} terjual',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: _primary)),
              ),
            )),
          const Padding(
            padding: EdgeInsets.fromLTRB(8, 16, 8, 6),
            child: Text('Stok Menipis (< 5)',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textDark)),
          ),
          if (controller.lowStockProducts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Text('Semua stok aman.'),
            )
          else
            ...controller.lowStockProducts.map((p) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _danger.withValues(alpha: 0.12),
                  child: const Icon(Icons.warning_amber_rounded,
                      color: _danger),
                ),
                title: Text(p.name,
                    style:
                    const TextStyle(fontWeight: FontWeight.w600)),
                trailing: Text('Sisa ${p.stock}',
                    style: const TextStyle(
                        color: _danger, fontWeight: FontWeight.bold)),
              ),
            )),
        ],
      ),
    ));
  }
}
