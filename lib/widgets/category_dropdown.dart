import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_db/controllers/category_controller.dart';
import 'package:local_db/models/categories.dart';
import 'package:local_db/widgets/custom_text_field.dart';

class CategoryDropdown extends StatelessWidget {
  final int? value;
  final Function(int?) onChanged;
  final String label;
  final bool showAddOption;

  const CategoryDropdown({
    Key? key,
    this.value,
    required this.onChanged,
    this.label = 'categories',
    this.showAddOption = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final categoryController = Get.find<CategoryController>();

    return Obx(() {
      List<DropdownMenuItem<int>> items =
          categoryController.categories.map((cat) {
            return DropdownMenuItem<int>(
              value: cat.id,
              child: Text(cat.name ?? ''),
            );
          }).toList();

      if (showAddOption) {
        items.add(
          DropdownMenuItem<int>(
            value: -1,
            child: Row(
              children: [
                Icon(
                  Icons.add_circle_outline,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'add_new_category'.tr,
                  style: TextStyle(color: Theme.of(context).primaryColor),
                ),
              ],
            ),
          ),
        );
      }

      return DropdownButtonFormField<int>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.category),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        items: items,
        onChanged: (int? newValue) {
          if (newValue == -1) {
            _showAddCategoryDialog(context, categoryController);
          } else {
            onChanged(newValue);
          }
        },
      );
    });
  }

  void _showAddCategoryDialog(
    BuildContext context,
    CategoryController controller,
  ) {
    final TextEditingController textController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      AlertDialog(
        title: Text('add_new_category'.tr),
        content: Form(
          key: formKey,
          child: CustomTextField(
            controller: textController,
            label: 'category_name'.tr,
            prefixIcon: Icons.category,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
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
                final success = await controller.addCategory(
                  textController.text.trim(),
                );
                if (success) {
                  Get.back();
                  final newCategory = controller.categories.firstWhereOrNull(
                    (cat) =>
                        cat.name?.toLowerCase() ==
                        textController.text.trim().toLowerCase(),
                  );
                  if (newCategory != null) {
                    onChanged(newCategory.id);
                  }
                }
              }
            },
            child: Text('save'.tr),
          ),
        ],
      ),
    );
  }
}
