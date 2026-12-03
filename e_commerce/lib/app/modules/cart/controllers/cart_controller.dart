import 'package:get/get.dart';

import 'package:e_commerce/app/data/local/cart_local_datasource.dart';
import 'package:e_commerce/app/data/models/cart_item_model.dart';
import 'package:e_commerce/app/data/models/product_model.dart';

class CartController extends GetxController {
  static const taxRate = 0.11;
  static const freeShippingThreshold = 2000000;
  static const flatShippingFee = 25000;

  final CartLocalDataSource? _localDataSource;

  CartController({CartLocalDataSource? localDataSource}) : _localDataSource = localDataSource;

  final items = <CartItemModel>[].obs;

  // Sesi 11: id item yang dicentang untuk checkout (tidak disimpan ke Hive, default semua tercentang)
  final selectedIds = <String>{}.obs;

  CartLocalDataSource? get _dataSource =>
      _localDataSource ??
      (Get.isRegistered<CartLocalDataSource>() ? Get.find<CartLocalDataSource>() : null);

  int get totalItemCount => items.fold(0, (sum, item) => sum + item.quantity);

  List<CartItemModel> get selectedItems =>
      items.where((item) => selectedIds.contains(item.id)).toList();

  int get selectedItemCount => selectedItems.fold(0, (sum, item) => sum + item.quantity);

  bool get hasSelection => selectedItems.isNotEmpty;

  bool get isAllSelected =>
      items.isNotEmpty && items.every((item) => selectedIds.contains(item.id));

  bool isSelected(String id) => selectedIds.contains(id);

  // Rincian harga hanya menghitung item yang dicentang
  int get subtotal => selectedItems.fold(0, (sum, item) => sum + item.subtotal);

  int get tax => (subtotal * taxRate).round();

  int get shippingFee => !hasSelection || subtotal >= freeShippingThreshold ? 0 : flatShippingFee;

  int get totalAmount => subtotal + tax + shippingFee;

  @override
  void onInit() {
    super.onInit();
    _loadCartFromStorage();
  }

  void _loadCartFromStorage() {
    final savedItems = _dataSource?.getCartItems() ?? [];
    if (savedItems.isNotEmpty) {
      items.assignAll(savedItems);
      selectedIds.addAll(savedItems.map((item) => item.id));
    }
  }

  Future<void> addItemAsync(ProductModel product, {int quantity = 1, String size = '42'}) async {
    final newItem = CartItemModel(product: product, selectedSize: size, quantity: quantity);
    final existing = items.firstWhereOrNull((item) => item.id == newItem.id);

    selectedIds.add(newItem.id);
    if (existing == null) {
      items.add(newItem);
      await _dataSource?.saveCartItem(newItem);
    } else {
      existing.quantity += quantity;
      items.refresh();
      await _dataSource?.saveCartItem(existing);
    }
  }

  Future<void> increaseQuantity(String id) async {
    final item = items.firstWhereOrNull((item) => item.id == id);
    if (item == null) return;
    item.quantity++;
    items.refresh();
    await _dataSource?.saveCartItem(item);
  }

  Future<void> decreaseQuantity(String id) async {
    final item = items.firstWhereOrNull((item) => item.id == id);
    if (item == null) return;
    if (item.quantity <= 1) {
      await removeItem(id);
      return;
    }
    item.quantity--;
    items.refresh();
    await _dataSource?.saveCartItem(item);
  }

  void toggleSelection(String id) {
    if (!selectedIds.remove(id)) selectedIds.add(id);
  }

  void toggleSelectAll(bool selectAll) {
    if (selectAll) {
      selectedIds.addAll(items.map((item) => item.id));
    } else {
      selectedIds.clear();
    }
  }

  Future<void> removeItem(String id) async {
    items.removeWhere((item) => item.id == id);
    selectedIds.remove(id);
    await _dataSource?.removeCartItem(id);
  }

  /// Dipanggil setelah checkout: hanya item yang dicentang yang keluar dari keranjang.
  Future<void> removeSelectedAsync() async {
    for (final id in selectedItems.map((item) => item.id).toList()) {
      await removeItem(id);
    }
  }

  Future<void> clearCartAsync() async {
    items.clear();
    selectedIds.clear();
    await _dataSource?.clearCart();
  }
}
