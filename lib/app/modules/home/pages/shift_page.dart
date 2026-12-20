import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_controller.dart';

class ShiftPage extends StatelessWidget {
  final controller = Get.find<HomeController>();
  final cashInputC = TextEditingController();

  static const _primary = Color(0xFF1E3A8A);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);
  static const _textDark = Color(0xFF0F172A);

  ShiftPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: controller.isShiftOpen.value
                  ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _emerald.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('SHIFT AKTIF',
                        style: TextStyle(
                            color: _emerald,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                  const SizedBox(height: 12),
                  Text('Mulai: ${controller.shiftStartTime.value}'),
                  Text(
                      'Modal Awal Laci: Rp ${controller.shiftOpeningCash.value}'),
                  Text(
                      'Penjualan Tunai Shift Ini: Rp ${controller.shiftCashSales.value}'),
                  const Divider(height: 20),
                  Text(
                    'Ekspektasi Tunai: Rp ${controller.shiftOpeningCash.value + controller.shiftCashSales.value}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: _primary),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: cashInputC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Uang Fisik di Laci Sekarang (Rp)',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: _danger),
                      onPressed: () {
                        controller.closeShift(
                            int.tryParse(cashInputC.text) ?? 0);
                        cashInputC.clear();
                      },
                      child: const Text('Tutup Shift Kasir'),
                    ),
                  ),
                ],
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _danger.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('SHIFT TUTUP',
                        style: TextStyle(
                            color: _danger,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: cashInputC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Modal Awal Laci (Rp)',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: _emerald),
                      onPressed: () {
                        controller.openShift(
                            int.tryParse(cashInputC.text) ?? 0);
                        cashInputC.clear();
                      },
                      child: const Text('Buka Shift Kasir'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Riwayat Aktivitas Shift',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _textDark)),
          const SizedBox(height: 8),
          if (controller.shiftHistory.isEmpty)
            const Text('Belum ada riwayat buka/tutup shift.')
          else
            ...controller.shiftHistory.map((s) {
              final isOpen = s['action'] == 'BUKA SHIFT';
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: (isOpen ? _emerald : _danger)
                        .withValues(alpha: 0.12),
                    child: Icon(
                      isOpen ? Icons.lock_open_rounded : Icons.lock_rounded,
                      color: isOpen ? _emerald : _danger,
                    ),
                  ),
                  title: Text(
                    '${s['action']} • ${s['user']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    isOpen
                        ? '${s['time']}\nModal Awal: Rp ${s['openingCash']}'
                        : '${s['time']}\nEkspektasi: Rp ${s['expected']} | Fisik: Rp ${s['actual']} | Selisih: Rp ${s['diff']}',
                  ),
                  isThreeLine: true,
                  trailing: controller.isOwner
                      ? IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: _danger),
                    onPressed: () =>
                        controller.deleteShiftHistory(s['id']),
                  )
                      : null,
                ),
              );
            }),
        ],
      ),
    ));
  }
}
