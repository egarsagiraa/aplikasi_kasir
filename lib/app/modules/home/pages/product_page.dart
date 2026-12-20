import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../home_controller.dart';
import '../widgets/home_dialogs.dart';

class ProductPage extends StatelessWidget {
  final controller = Get.find<HomeController>();

  static const _primary = Color(0xFF1E3A8A);
  static const _emerald = Color(0xFF10B981);
  static const _danger = Color(0xFFEF4444);
  static const _textDark = Color(0xFF0F172A);

  ProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: TextField(
            onChanged: (v) => controller.searchQuery.value = v,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari nama produk...',
            ),
          ),
        ),
        SizedBox(
          height: 48,
          child: Obx(() => ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: [
              ...controller.categories.map((c) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(c),
                  selected: controller.selectedCategory.value == c,
                  onSelected: (_) =>
                  controller.selectedCategory.value = c,
                ),
              )),
              if (controller.isOwner)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ActionChip(
                    avatar: const Icon(Icons.edit, size: 16),
                    label: const Text('Kategori'),
                    onPressed: () =>
                        HomeDialogs.showCategoryDialog(controller),
                  ),
                ),
            ],
          )),
        ),
        Expanded(
          child: Obx(() {
            final list = controller.filteredProducts;
            if (list.isEmpty) {
              return const Center(child: Text('Produk tidak ditemukan.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.only(bottom: 80, top: 4),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final item = list[index];
                return Card(
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor: _primary.withValues(alpha: 0.1),
                      child: const Icon(Icons.inventory_2_outlined,
                          color: _primary),
                    ),
                    title: Text(item.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: _textDark)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                          '${item.category} • Rp ${item.price} • Stok: ${item.stock}'),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add_shopping_cart_rounded,
                              color: _emerald),
                          onPressed: () => controller.addToCart(item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined,
                              color: Colors.orange),
                          onPressed: () => HomeDialogs.showProductDialog(
                              controller,
                              product: item),
                        ),
                        if (controller.isOwner)
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: _danger),
                            onPressed: () => controller.deleteProduct(item.id),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
