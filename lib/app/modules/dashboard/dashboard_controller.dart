import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardController extends GetxController {
  final totalProducts = 0.obs;
  final totalUsers = 0.obs;
  final totalOrders = 0.obs;
  final recentProducts = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;

  final _supabase = Supabase.instance.client;

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  Future<void> loadStats() async {
    isLoading.value = true;
    try {
      final productsRes =
          await _supabase.from('products').select('id').count();
      totalProducts.value = productsRes.count;

      final usersRes =
          await _supabase.from('profiles').select('id').count();
      totalUsers.value = usersRes.count;

      final ordersRes =
          await _supabase.from('orders').select('id').count();
      totalOrders.value = ordersRes.count;

      final recent = await _supabase
          .from('products')
          .select()
          .order('created_at', ascending: false)
          .limit(5);
      recentProducts.value = List<Map<String, dynamic>>.from(recent);
    } catch (e) {
      // Tables might not exist yet — ignore errors
    } finally {
      isLoading.value = false;
    }
  }
}
