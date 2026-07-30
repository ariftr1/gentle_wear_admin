import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UsersController extends GetxController {
  final _supabase = Supabase.instance.client;

  final allUsers = <Map<String, dynamic>>[].obs;
  final filteredUsers = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadUsers();
    ever(searchQuery, (_) => _applyFilter());
  }

  Future<void> loadUsers() async {
    isLoading.value = true;
    try {
      final res = await _supabase
          .from('profiles')
          .select('id, full_name, email, role, created_at')
          .order('created_at', ascending: false);
      allUsers.value = List<Map<String, dynamic>>.from(res);
      _applyFilter();
    } catch (e) {
      debugPrint('Error loading users: $e');
      Get.snackbar('Error', 'Gagal memuat data user.',
          backgroundColor: const Color(0xFFFFEBEE),
          colorText: const Color(0xFFC62828));
    } finally {
      isLoading.value = false;
    }
  }

  void _applyFilter() {
    final q = searchQuery.value.toLowerCase().trim();
    if (q.isEmpty) {
      filteredUsers.value = allUsers.toList();
    } else {
      filteredUsers.value = allUsers.where((u) {
        final name = (u['full_name'] ?? '').toString().toLowerCase();
        final email = (u['email'] ?? '').toString().toLowerCase();
        return name.contains(q) || email.contains(q);
      }).toList();
    }
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void confirmDelete(Map<String, dynamic> user) {
    final name = user['full_name'] ?? user['email'] ?? 'user ini';
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Hapus User',
          style: _poppins(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin menghapus "$name"?',
              style: _poppins(fontSize: 14, color: const Color(0xFF333333)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFFE082)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 18, color: Color(0xFFF57F17)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Data akan dihapus dari tabel profiles. Untuk menghapus akun Authentication, lakukan melalui Supabase Dashboard → Authentication → Users.',
                      style: _poppins(fontSize: 12, color: const Color(0xFF795548)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Batal', style: _poppins(color: const Color(0xFF8A8A8A))),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              _deleteUser(user);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Hapus', style: _poppins(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteUser(Map<String, dynamic> user) async {
    final userId = user['id']?.toString() ?? '';
    if (userId.isEmpty) return;
    try {
      await _supabase.from('profiles').delete().eq('id', userId);
      allUsers.removeWhere((u) => u['id'] == userId);
      _applyFilter();
      Get.snackbar('Berhasil', 'User berhasil dihapus dari tabel profiles.',
          backgroundColor: const Color(0xFFE8F5E9),
          colorText: const Color(0xFF2E7D32));
    } catch (e) {
      debugPrint('Error deleting user: $e');
      Get.snackbar('Error', 'Gagal menghapus user: $e',
          backgroundColor: const Color(0xFFFFEBEE),
          colorText: const Color(0xFFC62828));
    }
  }

  TextStyle _poppins({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w400,
    Color color = const Color(0xFF1F1F1F),
  }) {
    return TextStyle(
      fontFamily: 'Poppins',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }
}
