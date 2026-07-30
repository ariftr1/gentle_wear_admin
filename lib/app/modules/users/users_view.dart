import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../layouts/admin_layout.dart';
import 'users_controller.dart';

class UsersView extends GetView<UsersController> {
  const UsersView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'User',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Daftar User',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F1F1F),
                ),
              ),
              const Spacer(),
              Obx(() => Text(
                    '${controller.filteredUsers.length} user',
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: const Color(0xFF8A8A8A)),
                  )),
              const SizedBox(width: 12),
              IconButton(
                onPressed: controller.loadUsers,
                icon: const Icon(Icons.refresh_rounded, color: Color(0xFFB08D57)),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Search bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: TextField(
              onChanged: controller.onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan nama atau email...',
                hintStyle:
                    GoogleFonts.poppins(fontSize: 13, color: const Color(0xFFBDBDBD)),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: Color(0xFF8A8A8A), size: 20),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              style: GoogleFonts.poppins(fontSize: 13),
            ),
          ),
          const SizedBox(height: 20),

          // Table
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                  child:
                      CircularProgressIndicator(color: Color(0xFFB08D57)));
            }
            if (controller.filteredUsers.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(60),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.people_outline,
                        size: 48, color: Color(0xFFCCCCCC)),
                    const SizedBox(height: 12),
                    Text(
                      controller.searchQuery.value.isNotEmpty
                          ? 'Tidak ada user yang cocok dengan pencarian.'
                          : 'Belum ada user terdaftar.',
                      style: GoogleFonts.poppins(
                          color: const Color(0xFF8A8A8A), fontSize: 14),
                    ),
                  ],
                ),
              );
            }

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor:
                        WidgetStateProperty.all(const Color(0xFFF8F5F0)),
                    headingTextStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: const Color(0xFF8A8A8A),
                    ),
                    dataTextStyle: GoogleFonts.poppins(fontSize: 13),
                    columnSpacing: 28,
                    columns: const [
                      DataColumn(label: Text('Avatar')),
                      DataColumn(label: Text('Nama Lengkap')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Tanggal Daftar')),
                      DataColumn(label: Text('Role')),
                      DataColumn(label: Text('Aksi')),
                    ],
                    rows: controller.filteredUsers.map((u) {
                      final name = (u['full_name'] ?? '').toString();
                      final email = (u['email'] ?? '-').toString();
                      final role = (u['role'] ?? 'user').toString();
                      final initial = name.isNotEmpty
                          ? name[0].toUpperCase()
                          : email.isNotEmpty
                              ? email[0].toUpperCase()
                              : 'U';

                      return DataRow(cells: [
                        // Avatar
                        DataCell(
                          CircleAvatar(
                            radius: 18,
                            backgroundColor:
                                const Color(0xFFB08D57).withValues(alpha: 0.15),
                            child: Text(
                              initial,
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFB08D57),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        // Nama
                        DataCell(Text(
                          name.isNotEmpty ? name : '-',
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                        )),
                        // Email
                        DataCell(Text(email,
                            style: GoogleFonts.poppins(
                                color: const Color(0xFF555555)))),
                        // Tanggal daftar
                        DataCell(Text(
                          u['created_at'] != null
                              ? _fmtDate(u['created_at'].toString())
                              : '-',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: const Color(0xFF8A8A8A)),
                        )),
                        // Role Badge
                        DataCell(_RoleBadge(role: role)),
                        // Aksi Hapus
                        DataCell(
                          IconButton(
                            onPressed: () => controller.confirmDelete(u),
                            icon: const Icon(Icons.delete_outline_rounded,
                                color: Colors.red, size: 20),
                            tooltip: 'Hapus User',
                          ),
                        ),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _fmtDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      return '${dt.day} ${months[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }
}

class _RoleBadge extends StatelessWidget {
  final String role;
  const _RoleBadge({required this.role});

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'admin';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isAdmin
            ? const Color(0xFFFFF8E1)
            : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isAdmin ? const Color(0xFFFFCC02) : const Color(0xFF81C784),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.shield_rounded : Icons.person_rounded,
            size: 12,
            color: isAdmin
                ? const Color(0xFFF57F17)
                : const Color(0xFF2E7D32),
          ),
          const SizedBox(width: 4),
          Text(
            isAdmin ? 'Admin' : 'User',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isAdmin
                  ? const Color(0xFFF57F17)
                  : const Color(0xFF2E7D32),
            ),
          ),
        ],
      ),
    );
  }
}
