import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:e_commerce/app/core/network/result.dart';
import 'package:e_commerce/app/core/theme/app_colors.dart';
import 'package:e_commerce/app/data/models/product_model.dart';
import 'package:e_commerce/app/data/repository/product_repository.dart';
import 'package:e_commerce/app/modules/cart/controllers/cart_controller.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class HomeController extends GetxController {
  HomeController(this._productRepository);

  final ProductRepository _productRepository;

  final products = <ProductModel>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final selectedCategory = 'Semua'.obs;
  final favoriteIds = <String>{}.obs;

  // Sesi 11: Pencarian real-time dengan debounce
  late final TextEditingController searchController;
  final searchInput = ''.obs; // berubah setiap ketikan
  final searchKeyword = ''.obs; // baru berubah setelah jeda 300ms, dipakai untuk menyaring
  Worker? _searchWorker;

  // Sesi 11: Opsi urutan di modal Filter & Sortir
  static const sortOptions = {
    'default': 'Paling Relevan',
    'price_asc': 'Harga Terendah',
    'price_desc': 'Harga Tertinggi',
    'rating': 'Rating Tertinggi',
  };
  final sortBy = 'default'.obs;

  // Sesi 11: Pilihan ukuran cepat dari tombol (+) di kartu produk
  static const availableSizes = ['39', '40', '41', '42', '43', '44'];
  final quickSize = '42'.obs;
  final quickQuantity = 1.obs;

  static const _catalog = <Map<String, dynamic>>[
    {
      'id': 'shoe-01',
      'name': 'Nike Air Jordan 1 Retro High',
      'category': 'Basketball',
      'price': 2499000,
      'rating': 4.9,
      'imageUrl': 'https://images.unsplash.com/photo-1552346154-21d32810aba3?w=500&q=80',
      'description':
          'Siluet basket ikonik berbahan kulit premium dengan bantalan Air untuk kenyamanan sepanjang hari.',
    },
    {
      'id': 'shoe-02',
      'name': 'Nike Air Force 1 07 Triple White',
      'category': 'Lifestyle',
      'price': 1549000,
      'rating': 4.8,
      'imageUrl': 'https://images.unsplash.com/photo-1595950653106-6c9ebd614d3a?w=500&q=80',
      'description':
          'Sneakers kulit serba putih dengan sol tebal yang mudah dipadukan untuk gaya harian.',
    },
    {
      'id': 'shoe-03',
      'name': 'Adidas Ultraboost Light Running',
      'category': 'Running',
      'price': 2899000,
      'rating': 4.7,
      'imageUrl': 'https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=500&q=80',
      'description':
          'Sepatu lari ringan dengan bantalan responsif dan upper rajut yang sirkulasi udaranya baik.',
    },
    {
      'id': 'shoe-04',
      'name': 'Puma Suede Classic XXI Black',
      'category': 'Casual',
      'price': 1099000,
      'rating': 4.6,
      'imageUrl': 'https://images.unsplash.com/photo-1608231387042-66d1773070a5?w=500&q=80',
      'description': 'Sepatu suede klasik dengan sol karet antiselip untuk aktivitas santai.',
    },
    {
      'id': 'shoe-05',
      'name': 'New Balance 574 Core Grey',
      'category': 'Lifestyle',
      'price': 1499000,
      'rating': 4.8,
      'imageUrl': 'https://images.unsplash.com/photo-1539185441755-769473a23570?w=500&q=80',
      'description': 'Perpaduan suede dan mesh dengan bantalan empuk untuk dipakai sepanjang hari.',
    },
    {
      'id': 'shoe-06',
      'name': 'Vans Old Skool Classic Skate',
      'category': 'Skate',
      'price': 999000,
      'rating': 4.7,
      'imageUrl': 'https://images.unsplash.com/photo-1525966222134-fcfa99b8ae77?w=500&q=80',
      'description': 'Sepatu skate kanvas dan suede dengan sol waffle yang mencengkeram kuat.',
    },
  ];

  // Katalog lokal cadangan saat server tidak bisa diakses
  static final _initialFallbackProducts = _catalog.map(ProductModel.fromMap).toList();

  // Kategori diambil dari produk yang sedang tampil, karena data server berganti
  List<String> get categories => [
    'Semua',
    ...{for (final product in products) product.category},
  ];

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
    // Filter baru dijalankan 300ms setelah pengguna berhenti mengetik, bukan tiap huruf
    _searchWorker = debounce<String>(
      searchInput,
      (value) => searchKeyword.value = value.trim().toLowerCase(),
      time: const Duration(milliseconds: 300),
    );
    // Sesi 07: Sinkronisasi data favorit dari database offline Hive CE
    favoriteIds.assignAll(_productRepository.getWishlist().map((e) => e.id));
    // Isi awal dengan data lokal agar UI langsung tampil cepat
    products.assignAll(_initialFallbackProducts);
    // Sesi 05 & 07: Fetch katalog terbaru (dengan fallback offline caching)
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    isLoading.value = true;
    errorMessage.value = '';

    final result = await _productRepository.fetchProducts();

    switch (result) {
      case Success(data: final remoteProducts):
        if (remoteProducts.isNotEmpty) {
          products.assignAll(remoteProducts);
          if (!categories.contains(selectedCategory.value)) selectedCategory.value = 'Semua';
        }
        Get.snackbar(
          'Katalog Berhasil Diperbarui',
          'Berhasil mengunduh ${remoteProducts.length} sepatu terbaru dari server!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          icon: const Icon(Icons.cloud_done_rounded, color: Colors.white),
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 2),
        );
      case Failure(error: final error):
        errorMessage.value = error;
        if (products.isNotEmpty) {
          Get.snackbar(
            'Mode Offline',
            'Koneksi ke server terputus. Menampilkan katalog terakhir yang sudah dimuat.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            icon: const Icon(Icons.wifi_off_rounded, color: Colors.white),
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 2),
          );
        }
        // Tetap sediakan produk lokal jika server tidak dapat diakses
        if (products.isEmpty) {
          products.assignAll(_initialFallbackProducts);
        }
    }

    isLoading.value = false;
  }

  CartController get cartController {
    if (Get.isRegistered<CartController>()) {
      return Get.find<CartController>();
    }
    return Get.put(CartController());
  }

  int get cartCount => cartController.totalItemCount;

  /// Gabungan filter kategori + kata kunci, lalu diurutkan sesuai pilihan sortir.
  List<ProductModel> get filteredProducts {
    final category = selectedCategory.value;
    final keyword = searchKeyword.value;
    final result = products.where((product) {
      final matchCategory = category == 'Semua' || product.category == category;
      final matchKeyword =
          keyword.isEmpty ||
          product.name.toLowerCase().contains(keyword) ||
          product.category.toLowerCase().contains(keyword);
      return matchCategory && matchKeyword;
    }).toList();

    switch (sortBy.value) {
      case 'price_asc':
        result.sort((a, b) => a.price.compareTo(b.price));
      case 'price_desc':
        result.sort((a, b) => b.price.compareTo(a.price));
      case 'rating':
        result.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return result;
  }

  bool get hasActiveFilter =>
      searchKeyword.value.isNotEmpty ||
      selectedCategory.value != 'Semua' ||
      sortBy.value != 'default';

  void changeCategory(String category) => selectedCategory.value = category;

  void onSearchChanged(String value) => searchInput.value = value;

  void clearSearch() {
    searchController.clear();
    searchInput.value = '';
    searchKeyword.value = ''; // tombol X langsung reset tanpa menunggu debounce
  }

  void changeSort(String option) => sortBy.value = option;

  void resetFilters() {
    clearSearch();
    selectedCategory.value = 'Semua';
    sortBy.value = 'default';
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    searchController.dispose();
    super.onClose();
  }

  bool isFavorite(String id) => favoriteIds.contains(id);

  // Sesi 07: Toggle status favorit dan simpan secara persisten ke database Hive CE
  Future<void> toggleFavorite(String productId) async {
    final product = products.firstWhereOrNull((p) => p.id == productId);
    if (product == null) return;

    final isNowFav = await _productRepository.toggleWishlist(product);
    if (isNowFav) {
      favoriteIds.add(productId);
      Get.snackbar(
        'Disimpan ke Wishlist',
        'Sepatu berhasil ditambahkan ke daftar favorit!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF4F46E5).withValues(alpha: 0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
        icon: const Icon(Icons.favorite, color: Colors.white),
      );
    } else {
      favoriteIds.remove(productId);
    }
  }

  void prepareQuickAdd() {
    quickSize.value = '42';
    quickQuantity.value = 1;
  }

  void selectQuickSize(String size) => quickSize.value = size;

  void increaseQuickQuantity() => quickQuantity.value++;

  void decreaseQuickQuantity() {
    if (quickQuantity.value > 1) quickQuantity.value--;
  }

  void addToCart(ProductModel product, {String size = '42', int quantity = 1}) {
    cartController.addItemAsync(product, size: size, quantity: quantity);
    Get.snackbar(
      'Ditambahkan',
      '$quantity× ${product.name} (Size $size) ditambahkan ke keranjang!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  void openDetail(ProductModel product) {
    Get.toNamed(Routes.DETAIL, arguments: product);
  }
}
