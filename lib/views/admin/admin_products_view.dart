import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../controllers/product_controller.dart';
import '../../models/product_model.dart';

class AdminProductsView extends StatefulWidget {
  const AdminProductsView({super.key});

  @override
  State<AdminProductsView> createState() => _AdminProductsViewState();
}

class _AdminProductsViewState extends State<AdminProductsView> {
  final ProductController productController = Get.find<ProductController>();
  final ImagePicker picker = ImagePicker();

  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final categoryCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final stockCtrl = TextEditingController();

  final RxString pickedImagePath = "".obs;

  @override
  void dispose() {
    nameCtrl.dispose();
    priceCtrl.dispose();
    categoryCtrl.dispose();
    descCtrl.dispose();
    stockCtrl.dispose();
    super.dispose();
  }

  // ================= IMAGE PICKER =================
  Future<void> pickImage() async {
    final img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) pickedImagePath.value = img.path;
  }

  Widget _adminImage(String path) {
    if (path.isEmpty) {
      return const Icon(Icons.image, color: Colors.grey);
    }
    final file = File(path);
    if (!file.existsSync()) {
      return const Icon(Icons.broken_image, color: Colors.grey);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(file, fit: BoxFit.cover),
    );
  }

  // ================= ADD / EDIT =================
  void openProductDialog({ProductModel? product}) {
    if (product != null) {
      nameCtrl.text = product.name;
      priceCtrl.text = product.price.toString();
      categoryCtrl.text = product.category;
      descCtrl.text = product.description;
      stockCtrl.text = product.stock.toString();
      pickedImagePath.value = product.imagePath;
    } else {
      nameCtrl.clear();
      priceCtrl.clear();
      categoryCtrl.clear();
      descCtrl.clear();
      stockCtrl.clear();
      pickedImagePath.value = "";
    }

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(product == null ? "Add Product" : "Edit Product"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _field(nameCtrl, "Product Name"),
              _field(priceCtrl, "Price", keyboard: TextInputType.number),
              _field(stockCtrl, "Stock", keyboard: TextInputType.number),
              _field(categoryCtrl, "Category"),
              _field(descCtrl, "Description", maxLines: 3),
              const SizedBox(height: 12),
              Obx(
                () => Container(
                  height: 130,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: pickedImagePath.value.isEmpty
                      ? const Center(child: Text("No image selected"))
                      : _adminImage(pickedImagePath.value),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.image),
                label: const Text("Pick Image"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.isEmpty ||
                  priceCtrl.text.isEmpty ||
                  categoryCtrl.text.isEmpty ||
                  stockCtrl.text.isEmpty) {
                Get.snackbar("Error", "All fields are required");
                return;
              }

              final price = double.tryParse(priceCtrl.text);
              final stock = int.tryParse(stockCtrl.text);

              if (price == null || stock == null) {
                Get.snackbar("Error", "Invalid price or stock");
                return;
              }

              if (product == null) {
                productController.addProduct(
                  ProductModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameCtrl.text,
                    price: price,
                    category: categoryCtrl.text,
                    description: descCtrl.text,
                    imagePath: pickedImagePath.value,
                    stock: stock,
                  ),
                );
              } else {
                product.name = nameCtrl.text;
                product.price = price;
                product.category = categoryCtrl.text;
                product.description = descCtrl.text;
                product.imagePath = pickedImagePath.value;
                product.stock = stock;
                productController.products.refresh();
              }

              Get.back();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0F172A) : const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Manage Products"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openProductDialog(),
        icon: const Icon(Icons.add),
        label: const Text("Add Product"),
      ),
      body: Obx(() {
        final list = productController.filteredProducts;

        if (list.isEmpty) {
          return const Center(child: Text("No products found"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final p = list[i];

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo.withOpacity(0.12),
                    Colors.indigo.withOpacity(0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  ),
                ],
                border: Border.all(color: Colors.indigo.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: _adminImage(p.imagePath),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "₹${p.price} • ${p.category}",
                          style: TextStyle(
                              color: Colors.grey.shade700, fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Stock: ${p.stock}",
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == "edit") {
                        openProductDialog(product: p);
                      } else if (v == "delete") {
                        productController.deleteProduct(p.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: "edit", child: Text("Edit")),
                      PopupMenuItem(value: "delete", child: Text("Delete")),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border:
              OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
