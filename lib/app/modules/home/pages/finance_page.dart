import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_controller.dart';
import '../widgets/stat_card.dart';

class FinancePage extends StatelessWidget {
  final controller = Get.find<HomeController>();

  static const _primary = Color(0xFF1E3A8A);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);

  FinancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
          child: Row(
            children: [
              StatCard(
                title: 'Pemasukan',
                value: 'Rp ${controller.totalIncome}',
                icon: Icons.arrow_downward_rounded,
                color: _emerald,
              ),
              StatCard(
                title: 'Pengeluaran',
                value: 'Rp ${controller.totalExpense}',
                icon: Icons.arrow_upward_rounded,
                color: _danger,
              ),
            ],
          ),
        ),
        Card(
          color: _primary,
          child: ListTile(
            title: const Text('Saldo Bersih',
                style: TextStyle(color: Colors.white70)),
            trailing: Text('Rp ${controller.netBalance}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                    color: Colors.white)),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 80, top: 4),
            itemCount: controller.finances.length,
            itemBuilder: (context, i) {
              final f = controller.finances[i];
              final isIncome = f.type == 'INCOME';
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: (isIncome ? _emerald : _danger)
                        .withValues(alpha: 0.12),
                    child: Icon(
                      isIncome
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      color: isIncome ? _emerald : _danger,
                    ),
                  ),
                  title: Text(f.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${f.date}\n${f.shift}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${isIncome ? '+' : '-'} Rp ${f.amount}',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isIncome ? _emerald : _danger)),
                      if (controller.isOwner)
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: _danger),
                          onPressed: () =>
                              controller.deleteFinanceRecord(f.id),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ));
  }
}
