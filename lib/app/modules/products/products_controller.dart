import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductsController extends GetxController {
  final products = <Map<String, dynamic>>[].obs;
  final categories = <String>[].obs;
  final isLoading = true.obs;
  final isSaving = false.obs;

  // Variant state
  final variants = <Map<String, dynamic>>[].obs;
  final isLoadingVariants = false.obs;
  final variantColorController = TextEditingController();
  final variantSizeController = TextEditingController();
  final variantStockController = TextEditingController();

  final _supabase = Supabase.instance.client;

  // Form fields
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final selectedCategory = RxnString();
  final imageUrlController = TextEditingController();

  Uint8List? pickedImageBytes;
  String? pickedImageName;
  final pickedImagePath = Rxn<String>();

  @override
  void onInit() {
    super.onInit();
    loadCategories();
    loadProducts();
  }

  Future<void> loadProducts() async {
    isLoading.value = true;
    try {
      final res = await _supabase
          .from('products')
          .select()
          .order('created_at', ascending: false);
      products.value = List<Map<String, dynamic>>.from(res);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat produk: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCategories() async {
    try {
      final res = await _supabase.from('categories').select().order('name');
      final listData = List<Map<String, dynamic>>.from(res);
      categories.value = listData.map((e) => e['name'] as String).toList();
      debugPrint('Loaded categories: ${categories.length}');
    } catch (e) {
      debugPrint('Error memuat kategori: $e');
      Get.snackbar(
        'Error',
        'Gagal memuat kategori: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      pickedImageBytes = result.files.single.bytes;
      pickedImageName = result.files.single.name;
      pickedImagePath.value = pickedImageName;
    }
  }

  Future<String?> uploadImage() async {
    if (pickedImageBytes == null || pickedImageName == null) return null;
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_$pickedImageName';
      _supabase.storage
          .from('products')
          .uploadBinary(fileName, pickedImageBytes!);

      final url = _supabase.storage.from('products').getPublicUrl(fileName);
      return url;
    } catch (e) {
      Get.snackbar(
        'Storage Error',
        'Gagal upload gambar: $e',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return null;
    }
  }

  void clearForm() {
    nameController.clear();
    priceController.clear();
    descriptionController.clear();
    selectedCategory.value = null;
    imageUrlController.clear();
    pickedImageBytes = null;
    pickedImageName = null;
    pickedImagePath.value = null;
  }

  void fillFormForEdit(Map<String, dynamic> product) {
    nameController.text = product['name'] ?? '';
    priceController.text = (product['price'] ?? '').toString();
    descriptionController.text = product['description'] ?? '';

    final catName = product['category'];
    if (categories.contains(catName)) {
      selectedCategory.value = catName;
    } else {
      selectedCategory.value = null;
    }

    imageUrlController.text = product['image_url'] ?? '';
    pickedImageBytes = null;
    pickedImageName = null;
    pickedImagePath.value = null;
  }

  Future<void> saveProduct({String? editId}) async {
    if (nameController.text.isEmpty ||
        priceController.text.isEmpty ||
        selectedCategory.value == null) {
      Get.snackbar(
        'Validasi',
        'Nama, harga, dan kategori harus diisi',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }
    isSaving.value = true;
    try {
      String? uploadedUrl;
      if (pickedImageBytes != null) {
        uploadedUrl = await uploadImage();
      }

      final data = {
        'name': nameController.text.trim(),
        'price': double.tryParse(priceController.text.trim()) ?? 0,
        'description': descriptionController.text.trim(),
        'category': selectedCategory.value,
        'image_url': uploadedUrl ?? imageUrlController.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (editId == null) {
        data['created_at'] = DateTime.now().toIso8601String();
        await _supabase.from('products').insert(data);
        Get.snackbar(
          'Berhasil',
          'Produk berhasil ditambahkan',
          backgroundColor: const Color(0xFF5CB85C),
          colorText: Colors.white,
        );
      } else {
        await _supabase.from('products').update(data).eq('id', editId);
        Get.snackbar(
          'Berhasil',
          'Produk berhasil diperbarui',
          backgroundColor: const Color(0xFF5CB85C),
          colorText: Colors.white,
        );
      }
      Get.back();
      clearForm();
      loadProducts();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menyimpan produk: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _supabase.from('products').delete().eq('id', id);
      Get.snackbar(
        'Berhasil',
        'Produk dihapus',
        backgroundColor: const Color(0xFF5CB85C),
        colorText: Colors.white,
      );
      loadProducts();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus produk: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ===== VARIANT CRUD =====

  Future<void> loadVariants(String productId) async {
    isLoadingVariants.value = true;
    try {
      final res = await _supabase
          .from('product_variants')
          .select()
          .eq('product_id', productId)
          .order('created_at', ascending: true);
      variants.value = List<Map<String, dynamic>>.from(res);
      debugPrint('Loaded variants: ${variants.length}');
    } catch (e) {
      debugPrint('Error memuat varian: $e');
      Get.snackbar('Error', 'Gagal memuat varian: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoadingVariants.value = false;
    }
  }

  void clearVariantForm() {
    variantColorController.clear();
    variantSizeController.clear();
    variantStockController.clear();
  }

  void fillVariantForm(Map<String, dynamic> variant) {
    variantColorController.text = variant['color'] ?? '';
    variantSizeController.text = variant['size'] ?? '';
    variantStockController.text = (variant['stock'] ?? 0).toString();
  }

  Future<void> addVariant(String productId) async {
    if (variantColorController.text.isEmpty ||
        variantSizeController.text.isEmpty ||
        variantStockController.text.isEmpty) {
      Get.snackbar('Validasi', 'Warna, ukuran, dan stok harus diisi',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }
    try {
      await _supabase.from('product_variants').insert({
        'product_id': productId,
        'color': variantColorController.text.trim(),
        'size': variantSizeController.text.trim(),
        'stock': int.tryParse(variantStockController.text.trim()) ?? 0,
      });
      Get.snackbar('Berhasil', 'Varian ditambahkan',
          backgroundColor: const Color(0xFF5CB85C), colorText: Colors.white);
      clearVariantForm();
      loadVariants(productId);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambah varian: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> updateVariant(String variantId, String productId) async {
    if (variantColorController.text.isEmpty ||
        variantSizeController.text.isEmpty ||
        variantStockController.text.isEmpty) {
      Get.snackbar('Validasi', 'Warna, ukuran, dan stok harus diisi',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }
    try {
      await _supabase.from('product_variants').update({
        'color': variantColorController.text.trim(),
        'size': variantSizeController.text.trim(),
        'stock': int.tryParse(variantStockController.text.trim()) ?? 0,
      }).eq('id', variantId);
      Get.snackbar('Berhasil', 'Varian diperbarui',
          backgroundColor: const Color(0xFF5CB85C), colorText: Colors.white);
      clearVariantForm();
      loadVariants(productId);
    } catch (e) {
      Get.snackbar('Error', 'Gagal memperbarui varian: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> deleteVariant(String variantId, String productId) async {
    try {
      await _supabase.from('product_variants').delete().eq('id', variantId);
      Get.snackbar('Berhasil', 'Varian dihapus',
          backgroundColor: const Color(0xFF5CB85C), colorText: Colors.white);
      loadVariants(productId);
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus varian: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    priceController.dispose();
    descriptionController.dispose();
    imageUrlController.dispose();
    variantColorController.dispose();
    variantSizeController.dispose();
    variantStockController.dispose();
    super.onClose();
  }
}
