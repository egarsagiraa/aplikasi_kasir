import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../data/models/activity_log_model.dart';
import '../../data/models/cart_item_model.dart';
import '../../data/models/finance_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/transaction_model.dart';
import '../../data/services/notification_service.dart';
import '../../routes/app_routes.dart';

class HomeController extends GetxController {
  final box = GetStorage();
  final notif = NotificationService();

  // 0: Dashboard, 1: Produk, 2: Keranjang, 3: Riwayat/Void, 4: Keuangan, 5: Shift, 6: Log
  var selectedMenu = 1.obs;

  var products = <ProductModel>[].obs;
  var cart = <CartItemModel>[].obs;
  var finances = <FinanceModel>[].obs;
  var activityLogs = <ActivityLogModel>[].obs;
  var transactions = <TransactionModel>[].obs;
  final openBills = [].obs;

  // Filter & Kategori Produk (dinamis, tersimpan di GetStorage)
  var searchQuery = ''.obs;
  var selectedCategory = 'Semua'.obs;
  var categories = ['Semua', 'Makanan', 'Minuman', 'Snack', 'Umum'].obs;

  // Diskon & PPN di keranjang
  var discountPercent = 0.obs;
  var useTax = false.obs; // PPN 11%

  // Shift Kasir & Riwayat Shift (terpisah dari Log Aktivitas)
  var isShiftOpen = false.obs;
  var shiftOpeningCash = 0.obs;
  var shiftCashSales = 0.obs;
  var shiftStartTime = ''.obs;
  final shiftHistory = [].obs;

  // Daftar akun kasir terdaftar (khusus Owner)
  final cashiers = [].obs;

  String get currentUser => (box.read('currentUser') ?? 'User').toString();
  String get currentRole => (box.read('currentRole') ?? 'kasir').toString();
  bool get isOwner => currentRole == 'owner';

  String get activeShiftLabel => 'Shift $currentUser (${shiftStartTime.value})';

  @override
  void onInit() {
    super.onInit();
    selectedMenu.value = isOwner ? 0 : 1;
    loadCategories();
    loadProducts();
    loadFinances();
    loadLogs();
    loadTransactions();
    loadOpenBills();
    loadShift();
    loadShiftHistory();
    loadCashiers();
  }

  void changeMenu(int index) {
    selectedMenu.value = index;
    Get.back();
  }

  String _formattedNow() {
    final now = DateTime.now();
    final d = now.day.toString().padLeft(2, '0');
    final m = now.month.toString().padLeft(2, '0');
    final h = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    final s = now.second.toString().padLeft(2, '0');
    return '$d/$m/${now.year} $h:$min:$s';
  }

  String _hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  // --- GANTI PASSWORD (KHUSUS OWNER) ---
  bool changeOwnerPassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    if (!isOwner) {
      Get.snackbar('Akses Ditolak', 'Hanya Owner yang dapat mengganti password');
      return false;
    }
    if (oldPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      Get.snackbar('Gagal', 'Semua kolom wajib diisi');
      return false;
    }
    if (newPassword.length < 6) {
      Get.snackbar('Gagal', 'Password baru minimal 6 karakter');
      return false;
    }
    if (newPassword != confirmPassword) {
      Get.snackbar('Gagal', 'Konfirmasi password baru tidak cocok');
      return false;
    }

    List users = box.read('users') ?? [];
    int idx = users.indexWhere(
            (u) => u['username'] == currentUser && u['role'] == 'owner');
    if (idx == -1) {
      Get.snackbar('Gagal', 'Akun owner tidak ditemukan');
      return false;
    }

    final hashedOld = _hashPassword(oldPassword);
    if (users[idx]['password'] != hashedOld) {
      Get.snackbar('Gagal', 'Password lama salah');
      return false;
    }

    users[idx]['password'] = _hashPassword(newPassword);
    box.write('users', users);
    addLog('GANTI PASSWORD', 'Owner mengganti password akun');
    Get.snackbar('Berhasil', 'Password Owner berhasil diperbarui');
    return true;
  }

  // --- KELOLA AKUN KASIR (KHUSUS OWNER) ---
  void loadCashiers() {
    List users = box.read('users') ?? [];
    cashiers.value = users.where((u) => u['role'] == 'kasir').toList();
  }

  void deleteCashier(String username) {
    if (!isOwner) return;
    List users = box.read('users') ?? [];
    users.removeWhere((u) => u['username'] == username && u['role'] == 'kasir');
    box.write('users', users);
    loadCashiers();
    addLog('HAPUS KASIR', 'Owner menghapus akun kasir: $username');
    Get.snackbar('Berhasil', 'Akun kasir "$username" berhasil dihapus');
  }

  bool resetCashierPassword({
    required String username,
    required String newPassword,
    required String confirmPassword,
  }) {
    if (!isOwner) return false;
    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      Get.snackbar('Gagal', 'Password baru wajib diisi');
      return false;
    }
    if (newPassword.length < 6) {
      Get.snackbar('Gagal', 'Password minimal 6 karakter');
      return false;
    }
    if (newPassword != confirmPassword) {
      Get.snackbar('Gagal', 'Konfirmasi password tidak cocok');
      return false;
    }

    List users = box.read('users') ?? [];
    int idx = users.indexWhere(
            (u) => u['username'] == username && u['role'] == 'kasir');
    if (idx == -1) {
      Get.snackbar('Gagal', 'Akun kasir tidak ditemukan');
      return false;
    }

    users[idx]['password'] = _hashPassword(newPassword);
    box.write('users', users);
    loadCashiers();
    addLog('RESET PASSWORD KASIR', 'Owner mengganti password kasir: $username');
    Get.snackbar('Berhasil', 'Password kasir "$username" berhasil diubah');
    return true;
  }

  // --- KATEGORI PRODUK (KHUSUS OWNER) ---
  void loadCategories() {
    List? stored = box.read('categories');
    if (stored != null && stored.isNotEmpty) {
      categories.value = stored.map((e) => e.toString()).toList();
    }
  }

  void saveCategories() => box.write('categories', categories.toList());

  List get selectableCategories =>
      categories.where((c) => c != 'Semua').toList();

  void addCategory(String name) {
    if (!isOwner) {
      Get.snackbar('Akses Ditolak', 'Hanya Owner yang dapat menambah kategori');
      return;
    }
    final clean = name.trim();
    if (clean.isEmpty) return;
    if (categories.any((c) => c.toLowerCase() == clean.toLowerCase())) {
      Get.snackbar('Gagal', 'Kategori "$clean" sudah ada');
      return;
    }
    categories.add(clean);
    saveCategories();
    addLog('TAMBAH KATEGORI', 'Menambah kategori: $clean');
    Get.snackbar('Berhasil', 'Kategori "$clean" ditambahkan');
  }

  void deleteCategory(String name) {
    if (!isOwner || name == 'Semua' || name == 'Umum') return;
    categories.remove(name);
    if (selectedCategory.value == name) selectedCategory.value = 'Semua';
    saveCategories();
    addLog('HAPUS KATEGORI', 'Menghapus kategori: $name');
  }

  // --- LOAD & SAVE ---
  void loadProducts() {
    List stored = box.read('products') ?? [];
    products.value = stored.map((e) => ProductModel.fromJson(e)).toList();
  }

  void saveProducts() =>
      box.write('products', products.map((e) => e.toJson()).toList());

  void loadFinances() {
    List stored = box.read('finances') ?? [];
    finances.value = stored.map((e) => FinanceModel.fromJson(e)).toList();
  }

  void saveFinances() =>
      box.write('finances', finances.map((e) => e.toJson()).toList());

  void loadLogs() {
    List stored = box.read('activity_logs') ?? [];
    activityLogs.value =
        stored.map((e) => ActivityLogModel.fromJson(e)).toList();
  }

  void saveLogs() =>
      box.write('activity_logs', activityLogs.map((e) => e.toJson()).toList());

  void loadTransactions() {
    List stored = box.read('transactions') ?? [];
    transactions.value =
        stored.map((e) => TransactionModel.fromJson(e)).toList();
  }

  void saveTransactions() =>
      box.write('transactions', transactions.map((e) => e.toJson()).toList());

  void loadOpenBills() {
    List stored = box.read('open_bills') ?? [];
    openBills.value = List.from(stored);
  }

  void saveOpenBills() => box.write('open_bills', openBills.toList());

  void loadShift() {
    isShiftOpen.value = box.read('shift_open') ?? false;
    shiftOpeningCash.value = box.read('shift_opening') ?? 0;
    shiftCashSales.value = box.read('shift_cash_sales') ?? 0;
    shiftStartTime.value = box.read('shift_start') ?? '';
  }

  void saveShift() {
    box.write('shift_open', isShiftOpen.value);
    box.write('shift_opening', shiftOpeningCash.value);
    box.write('shift_cash_sales', shiftCashSales.value);
    box.write('shift_start', shiftStartTime.value);
  }

  // --- RIWAYAT SHIFT KASIR ---
  void loadShiftHistory() {
    List stored = box.read('shift_history') ?? [];
    shiftHistory.value = List.from(stored);
  }

  void saveShiftHistory() => box.write('shift_history', shiftHistory.toList());

  void openShift(int openingCash) {
    final now = _formattedNow();
    isShiftOpen.value = true;
    shiftOpeningCash.value = openingCash;
    shiftCashSales.value = 0;
    shiftStartTime.value = now;
    saveShift();

    shiftHistory.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'user': '$currentUser ($currentRole)',
      'action': 'BUKA SHIFT',
      'time': now,
      'openingCash': openingCash,
      'cashSales': 0,
      'expected': openingCash,
      'actual': null,
      'diff': null,
    });
    saveShiftHistory();
  }

  void closeShift(int actualCash) {
    final now = _formattedNow();
    final expected = shiftOpeningCash.value + shiftCashSales.value;
    final diff = actualCash - expected;

    shiftHistory.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'user': '$currentUser ($currentRole)',
      'action': 'TUTUP SHIFT',
      'time': now,
      'openingCash': shiftOpeningCash.value,
      'cashSales': shiftCashSales.value,
      'expected': expected,
      'actual': actualCash,
      'diff': diff,
    });
    saveShiftHistory();

    isShiftOpen.value = false;
    shiftOpeningCash.value = 0;
    shiftCashSales.value = 0;
    shiftStartTime.value = '';
    saveShift();

    Get.defaultDialog(
      title: 'Rekap Tutup Shift',
      middleText:
      'Seharusnya di laci: Rp $expected\nUang fisik: Rp $actualCash\nSelisih: Rp $diff',
      textConfirm: 'OK',
      onConfirm: () => Get.back(),
    );
  }

  void deleteShiftHistory(String id) {
    if (!isOwner) return;
    shiftHistory.removeWhere((s) => s['id'] == id);
    saveShiftHistory();
  }

  // --- LOG AKTIVITAS ---
  void addLog(String action, String detail) {
    activityLogs.insert(
      0,
      ActivityLogModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        user: currentUser,
        role: currentRole,
        action: action,
        detail: detail,
        timestamp: _formattedNow(),
      ),
    );
    saveLogs();
  }

  void deleteLog(String id) {
    if (!isOwner) return;
    activityLogs.removeWhere((l) => l.id == id);
    saveLogs();
  }

  void clearAllLogs() {
    if (!isOwner) return;
    activityLogs.clear();
    saveLogs();
    addLog('HAPUS SEMUA LOG', 'Owner membersihkan seluruh log');
  }

  // --- PRODUK & FILTER ---
  List<ProductModel> get filteredProducts {
    return products.where((p) {
      final matchQuery =
      p.name.toLowerCase().contains(searchQuery.value.toLowerCase());
      final matchCat = selectedCategory.value == 'Semua' ||
          p.category == selectedCategory.value;
      return matchQuery && matchCat;
    }).toList();
  }

  List<ProductModel> get lowStockProducts =>
      products.where((p) => p.stock < 5).toList();

  void addProduct(String name, String category, int price, int stock) {
    products.add(ProductModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      category: category,
      price: price,
      stock: stock,
    ));
    saveProducts();
    addLog('TAMBAH PRODUK', '$name ($category) - Rp $price, Stok: $stock');
  }

  void editProduct(
      String id, String name, String category, int price, int stock) {
    int i = products.indexWhere((p) => p.id == id);
    if (i != -1) {
      products[i] = ProductModel(
          id: id, name: name, category: category, price: price, stock: stock);
      products.refresh();
      saveProducts();
      addLog('EDIT PRODUK', '$name ($category) - Rp $price, Stok: $stock');
    }
  }

  void deleteProduct(String id) {
    if (!isOwner) return;
    final target = products.firstWhereOrNull((p) => p.id == id);
    products.removeWhere((p) => p.id == id);
    cart.removeWhere((c) => c.product.id == id);
    saveProducts();
    addLog('HAPUS PRODUK', 'Menghapus ${target?.name ?? 'produk'}');
  }

  // --- KERANJANG, DISKON, PPN ---
  void addToCart(ProductModel product) {
    if (product.stock <= 0) {
      Get.snackbar('Stok Habis', '${product.name} sedang kosong');
      return;
    }
    int i = cart.indexWhere((c) => c.product.id == product.id);
    if (i != -1) {
      if (cart[i].quantity < product.stock) {
        cart[i].quantity += 1;
        cart.refresh();
      } else {
        Get.snackbar('Batas Stok', 'Jumlah melebihi stok');
        return;
      }
    } else {
      cart.add(CartItemModel(product: product, quantity: 1));
    }
    Get.snackbar('Masuk Keranjang', '${product.name} ditambahkan',
        duration: const Duration(seconds: 1));
  }

  void decreaseCartQty(String productId) {
    int i = cart.indexWhere((c) => c.product.id == productId);
    if (i != -1) {
      if (cart[i].quantity > 1) {
        cart[i].quantity -= 1;
        cart.refresh();
      } else {
        cart.removeAt(i);
      }
    }
  }

  int get totalItems => cart.fold(0, (s, item) => s + item.quantity);
  int get cartSubtotal => cart.fold(0, (s, item) => s + item.subtotal);
  int get discountAmount =>
      ((cartSubtotal * discountPercent.value) / 100).round();
  int get taxAmount =>
      useTax.value ? (((cartSubtotal - discountAmount) * 11) / 100).round() : 0;
  int get grandTotal => (cartSubtotal - discountAmount) + taxAmount;

  // --- HOLD / OPEN BILL ---
  void holdCurrentCart(String customerName) {
    if (cart.isEmpty) return;
    openBills.insert(0, {
      'id':
      'BILL-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      'customer': customerName.isEmpty ? 'Pelanggan' : customerName,
      'time': _formattedNow(),
      'items': cart
          .map((c) => {'productId': c.product.id, 'qty': c.quantity})
          .toList(),
    });
    saveOpenBills();
    cart.clear();
    discountPercent.value = 0;
    addLog('HOLD BILL', 'Menyimpan pesanan sementara: $customerName');
    Get.snackbar('Disimpan', 'Pesanan masuk ke daftar Open Bill');
  }

  void restoreOpenBill(dynamic bill) {
    cart.clear();
    for (var item in (bill['items'] as List)) {
      final p = products.firstWhereOrNull((x) => x.id == item['productId']);
      if (p != null) {
        cart.add(CartItemModel(product: p, quantity: item['qty']));
      }
    }
    openBills.removeWhere((b) => b['id'] == bill['id']);
    saveOpenBills();
    addLog('BUKA BILL', 'Melanjutkan pesanan ${bill['customer']}');
  }

  // --- CHECKOUT (WAJIB SHIFT AKTIF) ---
  TransactionModel? checkout({
    required String paymentMethod,
    required int paidAmount,
  }) {
    if (!isShiftOpen.value) {
      Get.snackbar(
        'Shift Belum Dibuka',
        'Silakan buka shift di menu Shift Kasir terlebih dahulu sebelum checkout.',
      );
      return null;
    }
    if (cart.isEmpty) return null;

    final int subtotal = cartSubtotal;
    final int discount = discountAmount;
    final int tax = taxAmount;
    final int total = grandTotal;
    final int change = paymentMethod == 'CASH' ? (paidAmount - total) : 0;

    if (paymentMethod == 'CASH' && paidAmount < total) {
      Get.snackbar('Pembayaran Kurang', 'Uang tunai kurang dari total');
      return null;
    }

    final receiptItems = cart
        .map((c) => {
      'productId': c.product.id,
      'name': c.product.name,
      'qty': c.quantity,
      'price': c.product.price,
      'subtotal': c.subtotal,
    })
        .toList();

    for (var c in cart) {
      int pi = products.indexWhere((p) => p.id == c.product.id);
      if (pi != -1) {
        products[pi].stock -= c.quantity;
        if (products[pi].stock <= 3) {
          notif.showNotification('Stok Menipis!',
              '${products[pi].name} sisa ${products[pi].stock}');
        }
      }
    }
    products.refresh();
    saveProducts();

    final now = DateTime.now();
    final trxId = 'TRX-${now.millisecondsSinceEpoch.toString().substring(7)}';
    final timestamp = _formattedNow();

    final trx = TransactionModel(
      id: trxId,
      date: timestamp,
      cashier: '$currentUser ($currentRole)',
      method: paymentMethod,
      subtotal: subtotal,
      discount: discount,
      tax: tax,
      total: total,
      paid: paymentMethod == 'QRIS' ? total : paidAmount,
      change: change,
      status: 'PAID',
      items: receiptItems,
    );

    transactions.insert(0, trx);
    saveTransactions();

    finances.insert(
      0,
      FinanceModel(
        id: now.millisecondsSinceEpoch.toString(),
        title: 'Penjualan $trxId ($paymentMethod)',
        amount: total,
        type: 'INCOME',
        date: timestamp,
        shift: activeShiftLabel,
      ),
    );
    saveFinances();

    if (paymentMethod == 'CASH') {
      shiftCashSales.value += total;
      saveShift();
    }

    addLog('CHECKOUT ($paymentMethod)', '$trxId • Total Rp $total');
    notif.showNotification(
        'Transaksi Berhasil ($paymentMethod)', 'Total Rp $total');

    cart.clear();
    discountPercent.value = 0;
    useTax.value = false;
    return trx;
  }

  // --- VOID / REFUND (KHUSUS OWNER) ---
  void voidTransaction(String trxId) {
    if (!isOwner) {
      Get.snackbar('Akses Ditolak', 'Hanya Owner yang dapat void transaksi');
      return;
    }
    int i = transactions.indexWhere((t) => t.id == trxId);
    if (i == -1 || transactions[i].status == 'VOID') return;

    final trx = transactions[i];
    trx.status = 'VOID';
    transactions.refresh();
    saveTransactions();

    for (var item in trx.items) {
      int pi = products.indexWhere((p) => p.id == item['productId']);
      if (pi != -1) {
        products[pi].stock += (item['qty'] as int);
      }
    }
    products.refresh();
    saveProducts();

    finances.insert(
      0,
      FinanceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'REFUND/VOID ${trx.id}',
        amount: trx.total,
        type: 'EXPENSE',
        date: _formattedNow(),
        shift: activeShiftLabel,
      ),
    );
    saveFinances();

    addLog('VOID TRANSAKSI', '${trx.id} dibatalkan, stok dikembalikan');
    Get.snackbar('Berhasil', '${trx.id} di-void & stok dikembalikan');
  }

  // --- KEUANGAN (WAJIB SHIFT AKTIF) ---
  void addFinanceRecord({
    required String title,
    required int amount,
    required String type,
  }) {
    if (!isShiftOpen.value) {
      Get.snackbar(
        'Shift Belum Dibuka',
        'Silakan buka shift di menu Shift Kasir terlebih dahulu untuk mencatat keuangan.',
      );
      return;
    }
    finances.insert(
      0,
      FinanceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        amount: amount,
        type: type,
        date: _formattedNow(),
        shift: activeShiftLabel,
      ),
    );
    saveFinances();
    addLog(type == 'INCOME' ? 'TAMBAH PEMASUKAN' : 'TAMBAH PENGELUARAN',
        '$title • Rp $amount');
  }

  void deleteFinanceRecord(String id) {
    if (!isOwner) return;
    final target = finances.firstWhereOrNull((f) => f.id == id);
    finances.removeWhere((f) => f.id == id);
    saveFinances();
    addLog('HAPUS KEUANGAN', 'Menghapus ${target?.title ?? 'catatan'}');
  }

  // --- ANALITIK DASHBOARD ---
  int get totalPaidTransactions =>
      transactions.where((t) => t.status == 'PAID').length;
  int get totalOmzet => transactions
      .where((t) => t.status == 'PAID')
      .fold(0, (s, t) => s + t.total);

  List get topProducts {
    final Map<String, int> counter = {};
    for (var t in transactions.where((x) => x.status == 'PAID')) {
      for (var item in t.items) {
        final name = item['name'].toString();
        counter[name] = (counter[name] ?? 0) + (item['qty'] as int);
      }
    }
    final list = counter.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).toList();
  }

  int get totalIncome => finances
      .where((f) => f.type == 'INCOME')
      .fold(0, (sum, item) => sum + item.amount);
  int get totalExpense => finances
      .where((f) => f.type == 'EXPENSE')
      .fold(0, (sum, item) => sum + item.amount);
  int get netBalance => totalIncome - totalExpense;

  void logout() {
    addLog('LOGOUT', 'Keluar dari aplikasi');
    box.write('isLoggedIn', false);
    box.remove('currentUser');
    box.remove('currentRole');
    Get.offAllNamed(AppRoutes.LOGIN);
  }
}