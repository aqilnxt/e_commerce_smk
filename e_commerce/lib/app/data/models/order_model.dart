import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'product_model.dart';

/// Snapshot satu sepatu di dalam nota. Harga disalin saat checkout supaya
/// riwayat tidak berubah walau harga katalog naik di kemudian hari.
class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final String size;
  final int price;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.price,
    required this.quantity,
  });

  int get subtotal => price * quantity;

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'name': name,
    'imageUrl': imageUrl,
    'size': size,
    'price': price,
    'quantity': quantity,
    'subtotal': subtotal,
  };

  factory OrderItemModel.fromMap(Map<String, dynamic> map) => OrderItemModel(
    productId: map['productId']?.toString() ?? '',
    name: map['name']?.toString() ?? 'Sepatu KicksStore',
    imageUrl: map['imageUrl']?.toString() ?? '',
    size: map['size']?.toString() ?? '-',
    price: (map['price'] as num?)?.toInt() ?? 0,
    quantity: (map['quantity'] as num?)?.toInt() ?? 1,
  );
}

/// Satu dokumen nota di koleksi Firestore 'orders'.
class OrderModel {
  final String id;
  final String userId;
  final String userEmail;
  final String recipientName;
  final String recipientPhone;
  final String shippingAddress;
  final String courier;
  final String paymentMethod;
  final List<OrderItemModel> items;
  final int subtotal;
  final int tax;
  final int courierFee;
  final int discount;
  final int grandTotal;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.recipientName,
    required this.recipientPhone,
    required this.shippingAddress,
    required this.courier,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.courierFee,
    this.discount = 0,
    required this.grandTotal,
    this.status = 'Selesai',
    required this.createdAt,
  });

  int get totalQuantity => items.fold(0, (total, item) => total + item.quantity);

  String get formattedGrandTotal => formatRupiah(grandTotal);

  /// Contoh: 16 Nov 2026, 14:30. Fallback ke format angka jika locale id_ID belum dimuat.
  String get formattedDate {
    try {
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(createdAt);
    } catch (_) {
      return DateFormat('dd/MM/yyyy HH:mm').format(createdAt);
    }
  }

  // TUJUAN: Mengubah objek Dart menjadi Map<String, dynamic> siap kirim ke Firestore
  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'userEmail': userEmail,
    'recipientName': recipientName,
    'recipientPhone': recipientPhone,
    'shippingAddress': shippingAddress,
    'courier': courier,
    'paymentMethod': paymentMethod,
    'items': items.map((item) => item.toMap()).toList(),
    'subtotal': subtotal,
    'tax': tax,
    'courierFee': courierFee,
    'discount': discount,
    'grandTotal': grandTotal,
    'status': status,
    'createdAt': createdAt.toIso8601String(),
  };

  // TUJUAN: Membaca dokumen Firestore secara defensif terhadap Timestamp & format data
  factory OrderModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return OrderModel(
      id: docId ?? map['id']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      userEmail: map['userEmail']?.toString() ?? '',
      recipientName: map['recipientName']?.toString() ?? 'Pembeli KicksStore',
      recipientPhone: map['recipientPhone']?.toString() ?? '',
      shippingAddress: map['shippingAddress']?.toString() ?? '',
      courier: map['courier']?.toString() ?? 'Reguler',
      paymentMethod: map['paymentMethod']?.toString() ?? 'Transfer Bank',
      items: (map['items'] as List<dynamic>? ?? [])
          .map((item) => OrderItemModel.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList(),
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
      tax: (map['tax'] as num?)?.toInt() ?? 0,
      courierFee: (map['courierFee'] as num?)?.toInt() ?? 0,
      discount: (map['discount'] as num?)?.toInt() ?? 0,
      grandTotal: (map['grandTotal'] as num?)?.toInt() ?? 0,
      status: map['status']?.toString() ?? 'Selesai',
      createdAt: parseDate(map['createdAt']),
    );
  }

  /// Field tanggal bisa berupa Timestamp (diisi dari Console/serverTimestamp) atau String ISO.
  static DateTime parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }
}
