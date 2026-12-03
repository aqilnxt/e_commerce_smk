import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:e_commerce/app/data/models/order_model.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));

  final order = OrderModel(
    id: 'ORD-1',
    userId: 'uid-1',
    userEmail: 'siswa@sekolah.sch.id',
    recipientName: 'Ahmad Rizki',
    recipientPhone: '081234567890',
    shippingAddress: 'Jl. Merdeka No. 1, Bandung',
    courier: 'JNE Reguler',
    paymentMethod: 'COD (Bayar di Tempat)',
    items: const [
      OrderItemModel(productId: 'p1', name: 'Jordan', imageUrl: '', size: '42', price: 100, quantity: 2),
      OrderItemModel(productId: 'p2', name: 'Puma', imageUrl: '', size: '40', price: 50, quantity: 1),
    ],
    subtotal: 250,
    tax: 28,
    courierFee: 25000,
    grandTotal: 25278,
    createdAt: DateTime(2026, 11, 16, 14, 30),
  );

  test('toMap lalu fromMap menghasilkan nota yang sama', () {
    final copy = OrderModel.fromMap(order.toMap(), 'ORD-1');
    expect(copy.recipientPhone, '081234567890');
    expect(copy.items.length, 2);
    expect(copy.items.first.subtotal, 200);
    expect(copy.totalQuantity, 3);
    expect(copy.grandTotal, 25278);
    expect(copy.createdAt, order.createdAt);
  });

  test('createdAt bertipe Timestamp dan field kosong tidak bikin crash', () {
    final parsed = OrderModel.fromMap({
      'createdAt': Timestamp.fromDate(DateTime(2026, 11, 16, 14, 30)),
      'grandTotal': 1500.0,
    }, 'ORD-X');
    expect(parsed.createdAt, DateTime(2026, 11, 16, 14, 30));
    expect(parsed.grandTotal, 1500);
    expect(parsed.status, 'Selesai');
    expect(parsed.items, isEmpty);
  });

  test('tanggal dan total diformat ala Indonesia', () {
    expect(order.formattedDate, '16 Nov 2026, 14:30');
    expect(order.formattedGrandTotal, 'Rp 25.278');
  });
}
