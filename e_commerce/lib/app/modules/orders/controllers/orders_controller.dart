import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/data/models/order_model.dart';

class OrdersController extends GetxController {
  static const filterTabs = ['Semua', 'Diproses', 'Dikirim', 'Selesai'];

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final selectedTab = 0.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSubscription;

  List<OrderModel> get filteredOrders {
    if (selectedTab.value == 0) return orders;
    final status = filterTabs[selectedTab.value];
    return orders.where((order) => order.status == status).toList();
  }

  @override
  void onInit() {
    super.onInit();
    initOrderStream();
  }

  void selectTab(int index) => selectedTab.value = index;

  void initOrderStream() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) {
      // Tamu belum punya riwayat, tampilkan empty state saja
      orders.clear();
      isLoading.value = false;
      return;
    }

    final db = FirebaseFirestore.instance;
    _ordersSubscription?.cancel();

    // Sesi 10: Rantai Alur Mendengarkan Data Real-Time Cloud Firestore
    _ordersSubscription = db
        // 1. Wadah koleksi tempat semua nota transaksi belanja disimpan
        .collection('orders')
        // 2. Hanya nota milik akun yang sedang login (privasi data)
        .where('userId', isEqualTo: currentUserId)
        // 3. Pipa data real-time: setiap nota baru/berubah langsung dikirim ulang
        .snapshots()
        // 4. Listener yang bereaksi setiap snapshot tiba dari awan
        .listen(
          (snapshot) {
            // 5. Dokumen mentah -> OrderModel yang type-safe
            final fetched = snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList();

            // 6. Urutkan di HP agar tidak butuh composite index where + orderBy di server
            fetched.sort((a, b) => b.createdAt.compareTo(a.createdAt));

            // 7. Obx di OrdersView otomatis render ulang
            orders.assignAll(fetched);
            isLoading.value = false;
          },
          onError: (_) => isLoading.value = false,
        );
  }

  @override
  void onClose() {
    // Wajib dibatalkan supaya listener tidak jadi zombie yang terus menyedot kuota & baterai
    _ordersSubscription?.cancel();
    super.onClose();
  }
}
