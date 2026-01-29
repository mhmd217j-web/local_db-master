import 'package:get/get.dart';
import 'package:local_db/helpers/DBHelber.dart';
import 'package:local_db/models/categories.dart';

class CategoryController extends GetxController {
  final Dbhelber _dbHelper = Dbhelber();

  final RxList<Category> categories = <Category>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      isLoading.value = true;
      final result = await _dbHelper.getCategoriesWithTaskCount();
      categories.value = result;
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'failed_load_categories: $e'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addCategory(String name) async {
    try {
      if (categories.any(
        (cat) => cat.name?.toLowerCase() == name.toLowerCase(),
      )) {
        Get.snackbar(
          'warning'.tr,
          'already_category'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }

      final result = await _dbHelper.insertCategory(name);
      if (result > 0) {
        await loadCategories();
        Get.snackbar(
          'succeed'.tr,
          'success_add_category'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'error_add_category: $e'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      final result = await _dbHelper.deleteCategory(id);
      if (result > 0) {
        await loadCategories();
        Get.snackbar(
          'succeed'.tr,
          'success_delete_category'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'failed_delete_category: $e'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  List<String> getCategoryNames() {
    return categories.map((cat) => cat.name ?? '').toList();
  }
}
