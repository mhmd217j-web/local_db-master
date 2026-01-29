import 'package:get/get.dart';
import 'package:local_db/helpers/DBHelber.dart';
import 'package:local_db/models/tasks.dart';
import 'package:local_db/models/categories.dart';

class TaskController extends GetxController {
  final Dbhelber _dbHelper = Dbhelber();

  final RxList<Task> allTasks = <Task>[].obs;
  final RxList<Task> filteredTasks = <Task>[].obs;
  final RxString selectedFilter = 'All'.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
  }

  Future<void> loadTasks() async {
    try {
      isLoading.value = true;
      final tasks = await _dbHelper.getTasks();
      allTasks.value = tasks;
      applyFilter();
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'failed_load_tasks: $e'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addTask(String title, String description, int categoryId) async {
    try {
      final result = await _dbHelper.insertTask(title, description, categoryId);
      if (result > 0) {
        await loadTasks();
        Get.snackbar(
          'succeed'.tr,
          'success_add_task'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'error_add_task: $e'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> updateTask(
    int id,
    String title,
    String description,
    int categoryId,
    bool isCompleted,
  ) async {
    try {
      final result = await _dbHelper.updateTask(
        id,
        title,
        description,
        categoryId,
        isCompleted,
      );
      if (result > 0) {
        await loadTasks();
        Get.snackbar(
          'succeed'.tr,
          'success_edit_task'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'failed_edit_task: $e'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> toggleTaskCompletion(int id, bool isCompleted) async {
    try {
      final result = await _dbHelper.toggleTaskCompletion(id, isCompleted);
      if (result > 0) {
        await loadTasks();
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'failed_toggle_task: $e'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> deleteTask(int id) async {
    try {
      final result = await _dbHelper.deleteTask(id);
      if (result > 0) {
        await loadTasks();
        Get.snackbar(
          'succeed'.tr,
          'success_delete_task'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
        return true;
      }
      return false;
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'failed_delete_task: $e'.tr,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  void applyFilter() {
    if (selectedFilter.value == 'All') {
      filteredTasks.value = allTasks;
    } else {
      filteredTasks.value =
          allTasks
              .where(
                (task) => task.categoryId.toString() == selectedFilter.value,
              )
              .toList();
    }
  }

  void changeFilter(String filter) {
    selectedFilter.value = filter;
    applyFilter();
  }

  int getTaskCountByCategory(String category) {
    if (category == 'All') {
      return allTasks.length;
    }
    return allTasks
        .where((task) => task.categoryId.toString() == category)
        .length;
  }

  int get completedTasksCount =>
      allTasks.where((task) => task.isCompleted).length;
  int get pendingTasksCount =>
      allTasks.where((task) => !task.isCompleted).length;
}
