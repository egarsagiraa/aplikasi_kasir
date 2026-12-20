import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_controller.dart';
import 'pages/cart_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/finance_page.dart';
import 'pages/history_page.dart';
import 'pages/log_page.dart';
import 'pages/product_page.dart';
import 'pages/shift_page.dart';
import 'widgets/home_dialogs.dart';
import 'pages/cashier_page.dart';

class HomeView extends StatelessWidget {
  final controller = Get.put(HomeController());

  static const _primary = Color(0xFF1E3A8A);
  static const _danger = Color(0xFFEF4444);
  static const _textDark = Color(0xFF0F172A);

  HomeView({super.key});

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required int index,
    required int currentIndex,
    Widget? trailing,
  }) {
    final selected = currentIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        selected: selected,
        selectedTileColor: _primary.withValues(alpha: 0.1),
        leading: Icon(icon, color: selected ? _primary : Colors.grey.shade700),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected ? _primary : _textDark,
          ),
        ),
        trailing: trailing,
        onTap: () => controller.changeMenu(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Dashboard',
      'Kasir - Produk',
      'Keranjang & Checkout',
      'Riwayat Transaksi',
      'Pemasukan & Pengeluaran',
      'Shift Kasir',
      'Log Aktivitas',
      'Kelola Kasir',
    ];

    return Obx(() {
      final idx = controller.selectedMenu.value;
      return Scaffold(
        appBar: AppBar(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          title: Text(titles[idx]),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              tooltip: 'Sign Out',
              onPressed: controller.logout,
            ),
          ],
        ),
        drawer: Drawer(
          backgroundColor: Colors.white,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.point_of_sale_rounded,
                          color: Colors.white, size: 32),
                    ),
                    const SizedBox(height: 12),
                    const Text('Aplikasi Kasir',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                        '${controller.currentUser} • ${controller.currentRole.toUpperCase()}',
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (controller.isOwner)
                _drawerItem(
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    index: 0,
                    currentIndex: idx),
              _drawerItem(
                  icon: Icons.inventory_2_rounded,
                  title: 'Kasir (Produk)',
                  index: 1,
                  currentIndex: idx),
              _drawerItem(
                icon: Icons.shopping_cart_rounded,
                title: 'Keranjang & Checkout',
                index: 2,
                currentIndex: idx,
                trailing: controller.totalItems > 0
                    ? CircleAvatar(
                    radius: 11,
                    backgroundColor: _danger,
                    child: Text('${controller.totalItems}',
                        style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.bold)))
                    : null,
              ),
              _drawerItem(
                  icon: Icons.receipt_long_rounded,
                  title: 'Riwayat Transaksi',
                  index: 3,
                  currentIndex: idx),
              _drawerItem(
                  icon: Icons.account_balance_wallet_rounded,
                  title: 'Pemasukan & Pengeluaran',
                  index: 4,
                  currentIndex: idx),
              _drawerItem(
                  icon: Icons.access_time_rounded,
                  title: 'Shift Kasir',
                  index: 5,
                  currentIndex: idx),
              _drawerItem(
                  icon: Icons.history_rounded,
                  title: 'Log Aktivitas',
                  index: 6,
                  currentIndex: idx),
              if (controller.isOwner) ...[
                const Divider(height: 20, indent: 16, endIndent: 16),
                _drawerItem(
                    icon: Icons.people_outline_rounded,
                    title: 'Kelola Kasir',
                    index: 7,
                    currentIndex: idx),
                Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    leading:
                    const Icon(Icons.lock_reset_rounded, color: _primary),
                    title: const Text(
                      'Ganti Password',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: _textDark,
                      ),
                    ),
                    onTap: () {
                      Get.back();
                      HomeDialogs.showChangePasswordDialog(controller);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        body: IndexedStack(
          index: idx,
          children: [
            DashboardPage(),
            ProductPage(),
            CartPage(),
            HistoryPage(),
            FinancePage(),
            ShiftPage(),
            LogPage(),
            CashierPage(),
          ],
        ),
        floatingActionButton: idx == 1
            ? FloatingActionButton(
            onPressed: () => HomeDialogs.showProductDialog(controller),
            child: const Icon(Icons.add))
            : idx == 4
            ? FloatingActionButton(
            onPressed: () => HomeDialogs.showFinanceDialog(controller),
            child: const Icon(Icons.add))
            : null,
      );
    });
  }
}