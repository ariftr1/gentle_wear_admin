import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../layouts/admin_layout.dart';
import 'products_controller.dart';

class ProductsView extends GetView<ProductsController> {
  const ProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'Produk',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Text(
                'Daftar Produk',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F1F1F),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () {
                  controller.clearForm();
                  _showProductDialog(context, null);
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah Produk'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB08D57),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  textStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Table
          Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                  child:
                      CircularProgressIndicator(color: Color(0xFFB08D57)));
            }
            if (controller.products.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(60),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEEEEEE)),
                ),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.inventory_2_outlined,
                          size: 48, color: Color(0xFFCCCCCC)),
                      const SizedBox(height: 12),
                      Text('Belum ada produk',
                          style: GoogleFonts.poppins(
                              color: const Color(0xFF8A8A8A))),
                    ],
                  ),
                ),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                return Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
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
                            DataColumn(label: Text('Gambar')),
                            DataColumn(label: Text('Nama Produk')),
                            DataColumn(label: Text('Kategori')),
                            DataColumn(label: Text('Harga')),
                            DataColumn(label: Text('Aksi')),
                          ],
                          rows: controller.products.map((p) {
                            return DataRow(cells: [
                              DataCell(
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: p['image_url'] != null &&
                                          p['image_url'].toString().isNotEmpty
                                      ? Image.network(
                                          p['image_url'],
                                          width: 52,
                                          height: 52,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) =>
                                              _imgPlaceholder(),
                                        )
                                      : _imgPlaceholder(),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: 200,
                                  child: Text(
                                    p['name'] ?? '-',
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              DataCell(Text(p['category'] ?? '-')),
                              DataCell(
                                Text(
                                  p['price'] != null
                                      ? 'Rp ${_formatPrice(p['price'])}'
                                      : '-',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFFB08D57),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.style_outlined,
                                          size: 20, color: Color(0xFFB08D57)),
                                      tooltip: 'Varian',
                                      onPressed: () =>
                                          _showVariantDialog(context, p['id'], p['name'] ?? 'Produk'),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined,
                                          size: 20, color: Color(0xFF4A90D9)),
                                      tooltip: 'Edit',
                                      onPressed: () {
                                        controller.fillFormForEdit(p);
                                        _showProductDialog(context, p['id']);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          size: 20, color: Colors.red),
                                      tooltip: 'Hapus',
                                      onPressed: () =>
                                          _showDeleteDialog(context, p['id']),
                                    ),
                                  ],
                                ),
                              ),
                            ]);
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                );
              }
            );
          }),
        ],
      ),
    );
  }

  Widget _imgPlaceholder() {
    return Container(
      width: 52,
      height: 52,
      color: const Color(0xFFF0F0F0),
      child: const Icon(Icons.image_outlined,
          color: Color(0xFFBBBBBB), size: 24),
    );
  }

  String _formatPrice(dynamic price) {
    final num p = num.tryParse(price.toString()) ?? 0;
    return p.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  void _showProductDialog(BuildContext context, String? editId) {
    showDialog(
      context: context,
      builder: (ctx) => _ProductDialog(
        controller: controller,
        editId: editId,
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Produk',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text('Apakah Anda yakin ingin menghapus produk ini?',
            style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Batal',
                style:
                    GoogleFonts.poppins(color: const Color(0xFF8A8A8A))),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteProduct(id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Hapus', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showVariantDialog(BuildContext context, String productId, String productName) {
    controller.clearVariantForm();
    controller.loadVariants(productId);
    showDialog(
      context: context,
      builder: (ctx) => _VariantDialog(
        controller: controller,
        productId: productId,
        productName: productName,
      ),
    );
  }
}

class _ProductDialog extends StatelessWidget {
  final ProductsController controller;
  final String? editId;

  const _ProductDialog({required this.controller, this.editId});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 540,
        padding: const EdgeInsets.all(32),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    editId == null ? 'Tambah Produk' : 'Edit Produk',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _label('Nama Produk'),
                  const Text(' *', style: TextStyle(color: Colors.red)),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.nameController,
                decoration:
                    const InputDecoration(hintText: 'Contoh: Classic Linen Shirt'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _label('Harga'),
                  const Text(' *', style: TextStyle(color: Colors.red)),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: '299000'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _label('Kategori'),
                  const Text(' *', style: TextStyle(color: Colors.red)),
                ],
              ),
              const SizedBox(height: 8),
              Obx(() {
                // Ensure the selected value exists in the list to prevent crash
                final hasSelected = controller.categories.contains(controller.selectedCategory.value);
                final safeValue =
                    hasSelected ? controller.selectedCategory.value : null;

                return DropdownButtonFormField<String>(
                  initialValue: safeValue,
                  hint: const Text('Pilih Kategori'),
                  items: controller.categories.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat),
                    );
                  }).toList(),
                  onChanged: (val) {
                    controller.selectedCategory.value = val;
                  },
                );
              }),
              const SizedBox(height: 16),
              _label('Deskripsi'),
              const SizedBox(height: 8),
              TextField(
                controller: controller.descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                    hintText: 'Deskripsi produk...'),
              ),
              const SizedBox(height: 16),
              _label('Gambar'),
              const SizedBox(height: 8),
              Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Upload picker
                      OutlinedButton.icon(
                        onPressed: controller.pickImage,
                        icon: const Icon(Icons.upload_outlined, size: 18),
                        label: Text(
                          controller.pickedImagePath.value ??
                              'Pilih gambar dari komputer',
                          style: GoogleFonts.poppins(fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFB08D57)),
                          foregroundColor: const Color(0xFFB08D57),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('atau masukkan URL gambar:',
                          style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF8A8A8A))),
                      const SizedBox(height: 8),
                      TextField(
                        controller: controller.imageUrlController,
                        decoration: const InputDecoration(
                            hintText: 'https://...'),
                      ),
                    ],
                  )),
              const SizedBox(height: 28),
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.isSaving.value
                          ? null
                          : () => controller.saveProduct(editId: editId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F1F1F),
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: controller.isSaving.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white))
                          : Text(
                              editId == null ? 'Simpan Produk' : 'Perbarui',
                              style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600)),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF1F1F1F)),
    );
  }
}

// ===== VARIANT DIALOG =====
class _VariantDialog extends StatefulWidget {
  final ProductsController controller;
  final String productId;
  final String productName;

  const _VariantDialog({
    required this.controller,
    required this.productId,
    required this.productName,
  });

  @override
  State<_VariantDialog> createState() => _VariantDialogState();
}

class _VariantDialogState extends State<_VariantDialog> {
  String? editingVariantId;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Kelola Varian — ${widget.productName}',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const Divider(height: 24),

            // Form Tambah/Edit
            Text(
              editingVariantId == null ? 'Tambah Varian' : 'Edit Varian',
              style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.controller.variantColorController,
                    decoration: InputDecoration(
                      hintText: 'Warna (cth: Hitam)',
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: widget.controller.variantSizeController,
                    decoration: InputDecoration(
                      hintText: 'Ukuran (cth: L)',
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: widget.controller.variantStockController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Stok',
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    if (editingVariantId == null) {
                      widget.controller.addVariant(widget.productId);
                    } else {
                      widget.controller.updateVariant(
                          editingVariantId!, widget.productId);
                      setState(() => editingVariantId = null);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB08D57),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    editingVariantId == null ? 'Tambah' : 'Simpan',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
                if (editingVariantId != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() => editingVariantId = null);
                      widget.controller.clearVariantForm();
                    },
                    child: Text('Batal',
                        style: GoogleFonts.poppins(
                            color: const Color(0xFF8A8A8A))),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // List Varian
            Text(
              'Daftar Varian',
              style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Obx(() {
                if (widget.controller.isLoadingVariants.value) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFFB08D57)));
                }
                if (widget.controller.variants.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    alignment: Alignment.center,
                    child: Text(
                      'Belum ada varian untuk produk ini.',
                      style: GoogleFonts.poppins(
                          color: const Color(0xFF8A8A8A)),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: widget.controller.variants.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, color: Color(0xFFEEEEEE)),
                  itemBuilder: (context, index) {
                    final v = widget.controller.variants[index];
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F5F0),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          v['color'] ?? '-',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500, fontSize: 13),
                        ),
                      ),
                      title: Text(
                        'Ukuran: ${v['size'] ?? '-'}',
                        style: GoogleFonts.poppins(fontSize: 13),
                      ),
                      subtitle: Text(
                        'Stok: ${v['stock'] ?? 0}',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: const Color(0xFF8A8A8A)),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                size: 18, color: Color(0xFF4A90D9)),
                            tooltip: 'Edit',
                            onPressed: () {
                              widget.controller.fillVariantForm(v);
                              setState(
                                  () => editingVariantId = v['id']);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                size: 18, color: Colors.red),
                            tooltip: 'Hapus',
                            onPressed: () => widget.controller
                                .deleteVariant(v['id'], widget.productId),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
