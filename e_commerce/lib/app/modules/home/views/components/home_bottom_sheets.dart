import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import '../../controllers/home_controller.dart';

Widget _sheetHandle(bool isDark) => Center(
  child: Container(
    width: 40,
    height: 4,
    decoration: BoxDecoration(
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      borderRadius: BorderRadius.circular(2),
    ),
  ),
);

ShapeBorder get _sheetShape =>
    const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20)));

/// Sesi 11: Modal Filter & Sortir (kategori + urutan harga/rating).
void showFilterSortSheet(BuildContext context, HomeController controller) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final primaryText = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

  Get.bottomSheet(
    SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sheetHandle(isDark),
              const SizedBox(height: 16),
              Text(
                'Filter & Sortir',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryText),
              ),
              const SizedBox(height: 16),
              Text(
                'Urutkan',
                style: TextStyle(fontWeight: FontWeight.w600, color: primaryText),
              ),
              const SizedBox(height: 4),
              for (final entry in HomeController.sortOptions.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(entry.value),
                  trailing: controller.sortBy.value == entry.key
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                      : const Icon(Icons.circle_outlined),
                  onTap: () => controller.changeSort(entry.key),
                ),
              const SizedBox(height: 12),
              Text(
                'Kategori',
                style: TextStyle(fontWeight: FontWeight.w600, color: primaryText),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in controller.categories)
                    ChoiceChip(
                      label: Text(category),
                      selected: controller.selectedCategory.value == category,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        color: controller.selectedCategory.value == category
                            ? Colors.white
                            : primaryText,
                      ),
                      onSelected: (_) => controller.changeCategory(category),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: controller.resetFilters,
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      child: Text('Lihat ${controller.filteredProducts.length} Produk'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
    shape: _sheetShape,
    isScrollControlled: true,
  );
}

/// Sesi 11: Pemilih ukuran (39-44) + stepper kuantitas dari tombol (+) kartu produk.
void showSizeSelectorSheet(BuildContext context, HomeController controller, ProductModel product) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final primaryText = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
  controller.prepareQuickAdd();

  Get.bottomSheet(
    SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _sheetHandle(isDark),
              const SizedBox(height: 16),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: primaryText),
              ),
              const SizedBox(height: 4),
              Text(
                product.formattedPrice,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Ukuran',
                style: TextStyle(fontWeight: FontWeight.w600, color: primaryText),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final size in HomeController.availableSizes)
                    ChoiceChip(
                      label: Text(size),
                      selected: controller.quickSize.value == size,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: controller.quickSize.value == size ? Colors.white : primaryText,
                      ),
                      onSelected: (_) => controller.selectQuickSize(size),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Jumlah',
                    style: TextStyle(fontWeight: FontWeight.w600, color: primaryText),
                  ),
                  const Spacer(),
                  IconButton.outlined(
                    tooltip: 'Kurangi',
                    onPressed: controller.quickQuantity.value > 1
                        ? controller.decreaseQuickQuantity
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '${controller.quickQuantity.value}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'Tambah',
                    onPressed: controller.increaseQuickQuantity,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: Text(
                  'Tambah ke Keranjang • ${formatRupiah(product.price * controller.quickQuantity.value)}',
                ),
                onPressed: () {
                  Get.back();
                  controller.addToCart(
                    product,
                    size: controller.quickSize.value,
                    quantity: controller.quickQuantity.value,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
    backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
    shape: _sheetShape,
    isScrollControlled: true,
  );
}
