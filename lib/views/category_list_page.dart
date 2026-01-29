import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_db/controllers/category_controller.dart';
import 'package:local_db/widgets/custom_text_field.dart';

class CategoryListPage extends StatelessWidget {
  CategoryListPage({super.key});

  final CategoryController categoryController = Get.find<CategoryController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('categories'.tr)),
      body: Obx(() {
        if (categoryController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (categoryController.categories.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.category, size: 100, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'not_category'.tr,
                  style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: categoryController.categories.length,
          itemBuilder: (context, index) {
            final category = categoryController.categories[index];
            return Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.category)),
                title: Text(
                  category.name ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  '${category.taskCount} ${'tasks'.tr}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed:
                      () => _showDeleteConfirmation(context, category.id!),
                ),
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCategoryDialog(context),
        icon: const Icon(Icons.add),
        label: Text('add_category'.tr),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        title: Text('add_new_category'.tr),
        content: Form(
          key: formKey,
          child: CustomTextField(
            controller: controller,
            label: 'category_name'.tr,
            prefixIcon: Icons.category,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'please_enter_name_category'.tr;
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final success = await categoryController.addCategory(
                  controller.text.trim(),
                );
                if (success) {
                  Get.back();
                }
              }
            },
            child: Text('save'.tr),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int categoryId) {
    Get.dialog(
      AlertDialog(
        title: Text('delete_category'.tr),
        content: Text('are_you_delete_category'.tr),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final success = await categoryController.deleteCategory(
                categoryId,
              );
              if (success) {
                Get.back();
              }
            },
            child: Text('delete'.tr),
          ),
        ],
      ),
    );
  }
}
