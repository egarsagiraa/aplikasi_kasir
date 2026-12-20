import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_controller.dart';
import '../widgets/home_dialogs.dart';

class CartPage extends StatelessWidget {
  final controller = Get.find<HomeController>();
  final paymentMethod = 'CASH'.obs;
  final cashC = TextEditingController();
  final discountC = TextEditingController();
  final customerC = TextEditingController();

  static const _primary = Color(0xFF1E3A8A);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);
  static const _textDark = Color(0xFF0F172A);

  CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (controller.openBills.isNotEmpty) ...[
            const Text('Open Bill / Pesanan Tersimpan',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: _textDark)),
            const SizedBox(height: 6),
            ...controller.openBills.map((b) => Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              color: Colors.amber.shade50,
              child: ListTile(
                leading: const Icon(Icons.pause_circle_outline,
                    color: Colors.orange),
                title: Text('${b['customer']} (${b['id']})',
                    style:
                    const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(b['time']),
                trailing: TextButton(
                  child: const Text('Lanjutkan'),
                  onPressed: () => controller.restoreOpenBill(b),
                ),
              ),
            )),
            const Divider(height: 24),
          ],
          if (controller.cart.isEmpty)
            const Center(
                child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text('Keranjang masih kosong.')))
          else ...[
            ...controller.cart.map((item) => Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                title: Text(item.product.name,
                    style:
                    const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    'Rp ${item.product.price} x ${item.quantity} = Rp ${item.subtotal}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                        icon: const Icon(Icons.remove_circle_outline,
                            color: _danger),
                        onPressed: () => controller
                            .decreaseCartQty(item.product.id)),
                    Text('${item.quantity}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    IconButton(
                        icon: const Icon(Icons.add_circle_outline,
                            color: _emerald),
                        onPressed: () =>
                            controller.addToCart(item.product)),
                  ],
                ),
              ),
            )),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: discountC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Diskon (%)',
                      prefixIcon: Icon(Icons.percent),
                      isDense: true,
                    ),
                    onChanged: (v) => controller.discountPercent.value =
                        int.tryParse(v) ?? 0,
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('PPN 11%'),
                  selected: controller.useTax.value,
                  onSelected: (v) => controller.useTax.value = v,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal'),
                          Text('Rp ${controller.cartSubtotal}')
                        ]),
                    const SizedBox(height: 4),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Diskon'),
                          Text('- Rp ${controller.discountAmount}',
                              style: const TextStyle(color: _danger))
                        ]),
                    const SizedBox(height: 4),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('PPN 11%'),
                          Text('Rp ${controller.taxAmount}')
                        ]),
                    const Divider(height: 20),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL BAYAR',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          Text('Rp ${controller.grandTotal}',
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: _primary)),
                        ]),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Cash / Tunai')),
                    selected: paymentMethod.value == 'CASH',
                    onSelected: (_) => paymentMethod.value = 'CASH',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('QRIS')),
                    selected: paymentMethod.value == 'QRIS',
                    onSelected: (_) => paymentMethod.value = 'QRIS',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (paymentMethod.value == 'CASH')
              TextField(
                controller: cashC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Uang Tunai Diterima (Rp)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.qr_code_2_rounded,
                        size: 110, color: _textDark),
                    SizedBox(height: 6),
                    Text('Scan QRIS untuk membayar'),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.pause_rounded, size: 18),
                    label: const Text('Hold'),
                    onPressed: () {
                      Get.defaultDialog(
                        title: 'Simpan Open Bill',
                        radius: 16,
                        content: TextField(
                          controller: customerC,
                          decoration: const InputDecoration(
                              labelText: 'Nama Pelanggan / Meja'),
                        ),
                        textConfirm: 'Simpan',
                        buttonColor: _primary,
                        confirmTextColor: Colors.white,
                        onConfirm: () {
                          controller.holdCurrentCart(customerC.text.trim());
                          customerC.clear();
                          Get.back();
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.receipt_long_rounded, size: 18),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: _emerald),
                    onPressed: () {
                      final paid = paymentMethod.value == 'QRIS'
                          ? controller.grandTotal
                          : (int.tryParse(cashC.text) ?? 0);
                      final trx = controller.checkout(
                          paymentMethod: paymentMethod.value,
                          paidAmount: paid);
                      if (trx != null) {
                        cashC.clear();
                        discountC.clear();
                        HomeDialogs.showReceiptDialog(trx);
                      }
                    },
                    label: const Text('Bayar & Cetak Nota'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ));
  }
}
