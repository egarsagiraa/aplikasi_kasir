import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/transaction_model.dart';
import '../home_controller.dart';

class HomeDialogs {
  static const _primary = Color(0xFF1E3A8A);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);

  static void showChangePasswordDialog(HomeController controller) {
    final oldPwC = TextEditingController();
    final newPwC = TextEditingController();
    final confirmPwC = TextEditingController();

    Get.defaultDialog(
      title: 'Ganti Password Owner',
      radius: 16,
      content: Column(
        children: [
          TextField(
            controller: oldPwC,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password Lama',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: newPwC,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password Baru (min. 6 karakter)',
              prefixIcon: Icon(Icons.lock_reset_rounded),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: confirmPwC,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Konfirmasi Password Baru',
              prefixIcon: Icon(Icons.check_circle_outline),
            ),
          ),
        ],
      ),
      textConfirm: 'Simpan',
      textCancel: 'Batal',
      buttonColor: _primary,
      confirmTextColor: Colors.white,
      onConfirm: () {
        final ok = controller.changeOwnerPassword(
          oldPassword: oldPwC.text.trim(),
          newPassword: newPwC.text.trim(),
          confirmPassword: confirmPwC.text.trim(),
        );
        if (ok) Get.back();
      },
    );
  }

  static void showResetCashierPasswordDialog(
      HomeController controller, String username) {
    final newPwC = TextEditingController();
    final confirmPwC = TextEditingController();

    Get.defaultDialog(
      title: 'Reset Password: $username',
      radius: 16,
      content: Column(
        children: [
          TextField(
            controller: newPwC,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password Baru (min. 6 karakter)',
              prefixIcon: Icon(Icons.lock_reset_rounded),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: confirmPwC,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Konfirmasi Password Baru',
              prefixIcon: Icon(Icons.check_circle_outline),
            ),
          ),
        ],
      ),
      textConfirm: 'Simpan',
      textCancel: 'Batal',
      buttonColor: _primary,
      confirmTextColor: Colors.white,
      onConfirm: () {
        final ok = controller.resetCashierPassword(
          username: username,
          newPassword: newPwC.text.trim(),
          confirmPassword: confirmPwC.text.trim(),
        );
        if (ok) Get.back();
      },
    );
  }

  static void showCategoryDialog(HomeController controller) {
    final catC = TextEditingController();
    Get.defaultDialog(
      title: 'Kelola Kategori',
      radius: 16,
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: catC,
                    decoration: const InputDecoration(
                      labelText: 'Kategori Baru',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: _primary),
                  icon: const Icon(Icons.add, color: Colors.white),
                  onPressed: () {
                    controller.addCategory(catC.text);
                    catC.clear();
                  },
                ),
              ],
            ),
            const Divider(height: 20),
            Obx(() => Column(
              children: controller.selectableCategories.map((c) {
                final name = c.toString();
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  leading: const Icon(Icons.label_outline,
                      color: _primary, size: 20),
                  title: Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w500)),
                  trailing: name == 'Umum'
                      ? null
                      : IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: _danger, size: 20),
                    onPressed: () => controller.deleteCategory(name),
                  ),
                );
              }).toList(),
            )),
          ],
        ),
      ),
      textCancel: 'Tutup',
    );
  }

  static void showProductDialog(HomeController controller,
      {ProductModel? product}) {
    final nameC = TextEditingController(text: product?.name ?? '');
    final priceC = TextEditingController(
        text: product != null ? product.price.toString() : '');
    final stockC = TextEditingController(
        text: product != null ? product.stock.toString() : '');
    final catList = controller.selectableCategories;
    final initialCat = (product != null && catList.contains(product.category))
        ? product.category
        : (catList.isNotEmpty ? catList.first.toString() : 'Umum');
    final cat = initialCat.obs;

    Get.defaultDialog(
      title: product == null ? 'Tambah Produk' : 'Edit Produk',
      radius: 16,
      content: Column(
        children: [
          TextField(
              controller: nameC,
              decoration: const InputDecoration(
                  labelText: 'Nama Produk', prefixIcon: Icon(Icons.inventory))),
          const SizedBox(height: 10),
          Obx(() => DropdownButtonFormField<String>(
            value: cat.value,
            items: controller.selectableCategories
                .map((c) => DropdownMenuItem(
                value: c.toString(), child: Text(c.toString())))
                .toList(),
            onChanged: (v) => cat.value = v ?? 'Umum',
            decoration: const InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(Icons.category_outlined)),
          )),
          const SizedBox(height: 10),
          TextField(
              controller: priceC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Harga (Rp)', prefixIcon: Icon(Icons.payments))),
          const SizedBox(height: 10),
          TextField(
              controller: stockC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Stok', prefixIcon: Icon(Icons.numbers))),
        ],
      ),
      textConfirm: 'Simpan',
      textCancel: 'Batal',
      buttonColor: _primary,
      confirmTextColor: Colors.white,
      onConfirm: () {
        final name = nameC.text.trim();
        final price = int.tryParse(priceC.text) ?? 0;
        final stock = int.tryParse(stockC.text) ?? 0;
        if (name.isEmpty) return;
        if (product == null) {
          controller.addProduct(name, cat.value, price, stock);
        } else {
          controller.editProduct(product.id, name, cat.value, price, stock);
        }
        Get.back();
      },
    );
  }

  static void showFinanceDialog(HomeController controller) {
    final titleC = TextEditingController();
    final amountC = TextEditingController();
    final selectedType = 'EXPENSE'.obs;

    Get.defaultDialog(
      title: 'Catat Keuangan',
      radius: 16,
      content: Obx(() => Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Pengeluaran')),
                  selected: selectedType.value == 'EXPENSE',
                  selectedColor: _danger.withValues(alpha: 0.15),
                  onSelected: (_) => selectedType.value = 'EXPENSE',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Center(child: Text('Pemasukan')),
                  selected: selectedType.value == 'INCOME',
                  selectedColor: _emerald.withValues(alpha: 0.18),
                  onSelected: (_) => selectedType.value = 'INCOME',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
              controller: titleC,
              decoration: const InputDecoration(
                  labelText: 'Keterangan',
                  prefixIcon: Icon(Icons.description_outlined))),
          const SizedBox(height: 10),
          TextField(
              controller: amountC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Nominal (Rp)',
                  prefixIcon: Icon(Icons.payments_outlined))),
        ],
      )),
      textConfirm: 'Simpan',
      textCancel: 'Batal',
      buttonColor: _primary,
      confirmTextColor: Colors.white,
      onConfirm: () {
        final title = titleC.text.trim();
        final amount = int.tryParse(amountC.text) ?? 0;
        if (title.isEmpty || amount <= 0) return;
        controller.addFinanceRecord(
            title: title, amount: amount, type: selectedType.value);
        Get.back();
      },
    );
  }

  static void showReceiptDialog(TransactionModel trx) {
    Get.defaultDialog(
      title: 'Nota Pembayaran',
      radius: 16,
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text('APLIKASI KASIR',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _primary)),
            ),
            const Divider(height: 20),
            Text('ID     : ${trx.id}'),
            Text('Waktu  : ${trx.date}'),
            Text('Kasir  : ${trx.cashier}'),
            Text('Metode : ${trx.method}'),
            const Divider(height: 20),
            ...trx.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text('${item['name']} x${item['qty']}')),
                  Text('Rp ${item['subtotal']}'),
                ],
              ),
            )),
            const Divider(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Subtotal'),
              Text('Rp ${trx.subtotal}')
            ]),
            if (trx.discount > 0)
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Diskon'),
                Text('- Rp ${trx.discount}',
                    style: const TextStyle(color: _danger))
              ]),
            if (trx.tax > 0)
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('PPN 11%'),
                Text('Rp ${trx.tax}')
              ]),
            const SizedBox(height: 6),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('TOTAL',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Rp ${trx.total}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _primary))
            ]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Bayar'),
              Text('Rp ${trx.paid}')
            ]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Kembali'),
              Text('Rp ${trx.change}',
                  style: const TextStyle(
                      color: _emerald, fontWeight: FontWeight.w600))
            ]),
          ],
        ),
      ),
      textConfirm: 'Cetak / Tutup',
      buttonColor: _primary,
      confirmTextColor: Colors.white,
      onConfirm: () {
        Get.back();
        Get.snackbar('Cetak Nota', 'Nota ${trx.id} siap dicetak');
      },
    );
  }
}