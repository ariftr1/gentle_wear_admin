import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../layouts/admin_layout.dart';
import 'orders_controller.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'Pesanan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Daftar Pesanan',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F1F1F),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: controller.loadOrders,
                icon: const Icon(Icons.refresh_rounded,
                    color: Color(0xFFB08D57)),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 20),
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFFB08D57)));
            }
            if (controller.orders.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(60),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                ),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.receipt_long_outlined,
                          size: 48, color: Color(0xFFCCCCCC)),
                      const SizedBox(height: 12),
                      Text('Belum ada pesanan',
                          style: GoogleFonts.poppins(
                              color: const Color(0xFF8A8A8A))),
                    ],
                  ),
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
                    headingRowColor: WidgetStateProperty.all(
                        const Color(0xFFF8F5F0)),
                    headingTextStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: const Color(0xFF8A8A8A),
                    ),
                    dataTextStyle: GoogleFonts.poppins(fontSize: 14),
                    columnSpacing: 32,
                    columns: const [
                      DataColumn(label: Text('ID Pesanan')),
                      DataColumn(label: Text('User ID')),
                      DataColumn(label: Text('Total')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Tanggal')),
                    ],
                    rows: controller.orders.map((o) {
                      final status = o['status']?.toString();
                      return DataRow(cells: [
                        DataCell(Text(
                          o['id']?.toString().substring(0, 8) ?? '-',
                          style: GoogleFonts.poppins(fontSize: 13),
                        )),
                        DataCell(Text(
                          o['user_id']?.toString().substring(0, 8) ?? '-',
                          style: GoogleFonts.poppins(fontSize: 13),
                        )),
                        DataCell(Text(
                          o['total'] != null
                              ? 'Rp ${_fmt(o['total'])}'
                              : '-',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFB08D57)),
                        )),
                        DataCell(_StatusBadge(
                          status: status,
                          onChanged: (newVal) {
                            if (newVal != null && o['id'] != null) {
                              controller.updateOrderStatus(o['id'].toString(), newVal);
                            }
                          },
                        )),
                        DataCell(Text(
                          o['created_at'] != null
                              ? _fmtDate(o['created_at'])
                              : '-',
                          style: GoogleFonts.poppins(fontSize: 12),
                        )),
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

  String _fmt(dynamic price) {
    final num p = num.tryParse(price.toString()) ?? 0;
    return p.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  String _fmtDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return raw;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String? status;
  final ValueChanged<String?>? onChanged;

  const _StatusBadge({this.status, this.onChanged});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String label;

    switch (status) {
      case 'selesai':
        bgColor = const Color(0xFFE8F5E9);
        textColor = const Color(0xFF2E7D32);
        label = 'Selesai';
        break;
      case 'dikirim':
        bgColor = const Color(0xFFE3F2FD);
        textColor = const Color(0xFF1565C0);
        label = 'Dikirim';
        break;
      case 'dalam_perjalanan':
        bgColor = const Color(0xFFE3F2FD);
        textColor = const Color(0xFF1565C0);
        label = 'Dalam Perjalanan';
        break;
      case 'diproses':
        bgColor = const Color(0xFFFFF8E1);
        textColor = const Color(0xFFF57F17);
        label = 'Diproses';
        break;
      case 'dikemas':
        bgColor = const Color(0xFFF3E5F5);
        textColor = const Color(0xFF6A1B9A);
        label = 'Dikemas';
        break;
      default:
        bgColor = const Color(0xFFF5F5F5);
        textColor = const Color(0xFF8A8A8A);
        label = status ?? '-';
    }

    Widget badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          if (onChanged != null) ...[
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, size: 16, color: textColor),
          ],
        ],
      ),
    );

    if (onChanged == null) return badge;

    return PopupMenuButton<String>(
      initialValue: status,
      onSelected: onChanged,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'diproses', child: Text('Diproses')),
        PopupMenuItem(value: 'dikemas', child: Text('Dikemas')),
        PopupMenuItem(value: 'dikirim', child: Text('Dikirim')),
        PopupMenuItem(value: 'dalam_perjalanan', child: Text('Dalam Perjalanan')),
        PopupMenuItem(value: 'selesai', child: Text('Selesai')),
      ],
      child: badge,
    );
  }
}
