import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrdersController extends GetxController {
  final orders = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;

  final _supabase = Supabase.instance.client;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    isLoading.value = true;
    try {
      final res = await _supabase
          .from('orders')
          .select()
          .order('created_at', ascending: false);
      orders.value = List<Map<String, dynamic>>.from(res);
    } catch (e) {
      orders.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  String statusLabel(String? status) {
    switch (status) {
      case 'diproses': return 'Diproses';
      case 'dikemas': return 'Dikemas';
      case 'dikirim': return 'Dikirim';
      case 'dalam_perjalanan': return 'Dalam Perjalanan';
      case 'selesai': return 'Selesai';
      default: return status ?? '-';
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _supabase.from('orders').update({'status': newStatus}).eq('id', orderId);
      final index = orders.indexWhere((o) => o['id'] == orderId);
      if (index != -1) {
        orders[index]['status'] = newStatus;
        orders.refresh();
      }
      Get.snackbar('Sukses', 'Status pesanan berhasil diubah', 
          backgroundColor: const Color(0xFFE8F5E9), colorText: const Color(0xFF2E7D32));
    } catch (e) {
      Get.snackbar('Error', 'Gagal merubah status pesanan', 
          backgroundColor: const Color(0xFFFFEBEE), colorText: const Color(0xFFC62828));
    }
  }
}
