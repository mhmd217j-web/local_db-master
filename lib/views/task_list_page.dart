import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_db/controllers/category_controller.dart';
import 'package:local_db/controllers/task_controller.dart';
import 'package:local_db/helpers/routes.dart';
import 'package:local_db/models/tasks.dart';
import 'package:local_db/widgets/category_dropdown.dart';
import 'package:local_db/widgets/custom_text_field.dart';
import 'package:local_db/widgets/stats_card.dart';
import 'package:local_db/widgets/task_card.dart';

class TaskPage extends StatelessWidget {
  TaskPage({super.key});

  final TaskController taskController = Get.put(TaskController());
  final CategoryController categoryController = Get.put(CategoryController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('tasks'.tr),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.CATEGORIES),
            icon: const Icon(Icons.category),
            tooltip: 'categories'.tr,
          ),
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.SETTINGS),
            icon: const Icon(Icons.settings),
            tooltip: 'settings'.tr,
          ),
        ],
      ),
      body: Column(
        children: [
          Obx(
            () => StatsCard(
              allCount: taskController.allTasks.length,
              completedCount: taskController.completedTasksCount,
              pendingCount: taskController.pendingTasksCount,
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Obx(() {
              List<String> filterOptions = ['All'];
              for (var cat in categoryController.categories) {
                filterOptions.add(cat.id.toString());
              }

              return DropdownButtonFormField<String>(
                value: taskController.selectedFilter.value,
                decoration: InputDecoration(
                  labelText: 'filter_type'.tr,
                  prefixIcon: const Icon(Icons.filter_list),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items:
                    filterOptions.map((filterValue) {
                      String displayText =
                          filterValue == 'All'
                              ? 'all'.tr
                              : categoryController.categories
                                      .firstWhereOrNull(
                                        (c) => c.id.toString() == filterValue,
                                      )
                                      ?.name ??
                                  'Unknown';
                      return DropdownMenuItem(
                        value: filterValue,
                        child: Text(displayText),
                      );
                    }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    taskController.changeFilter(value);
                  }
                },
              );
            }),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: Obx(() {
              if (taskController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (taskController.filteredTasks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.task_alt, size: 100, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'not_tasks'.tr,
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: taskController.filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = taskController.filteredTasks[index];
                  return TaskCard(
                    task: task,
                    onEdit: () => _showEditTaskDialog(context, task),
                    onDelete: () => _showDeleteConfirmation(context, task.id!),
                    onToggleComplete:
                        (isCompleted) => taskController.toggleTaskCompletion(
                          task.id!,
                          isCompleted,
                        ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskDialog(context),
        icon: const Icon(Icons.add),
        label: Text('add_task'.tr),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    int? selectedCategoryId;

    Get.dialog(
      AlertDialog(
        title: Text('add_task'.tr),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: titleController,
                  label: 'title'.tr,
                  prefixIcon: Icons.title,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'please_enter_address'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: descriptionController,
                  label: 'description'.tr,
                  prefixIcon: Icons.description,
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'please_enter_description'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CategoryDropdown(
                  value: selectedCategoryId,
                  onChanged: (value) {
                    selectedCategoryId = value;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate() &&
                  selectedCategoryId != null) {
                final success = await taskController.addTask(
                  titleController.text,
                  descriptionController.text,
                  selectedCategoryId!,
                );
                if (success) {
                  Get.back();
                }
              } else if (selectedCategoryId == null) {
                Get.snackbar('warning'.tr, 'please_choose_category'.tr);
              }
            },
            child: Text('save'.tr),
          ),
        ],
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, Task task) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: task.title);
    final descriptionController = TextEditingController(text: task.description);
    int? selectedCategoryId = task.categoryId;
    bool isCompleted = task.isCompleted;

    Get.dialog(
      AlertDialog(
        title: Text('edit_task'.tr),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: titleController,
                  label: 'title'.tr,
                  prefixIcon: Icons.title,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'please_enter_address'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: descriptionController,
                  label: 'description'.tr,
                  prefixIcon: Icons.description,
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'please_enter_description'.tr;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CategoryDropdown(
                  value: selectedCategoryId,
                  onChanged: (value) {
                    selectedCategoryId = value;
                  },
                ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  title: Text('completed'.tr),
                  value: isCompleted,
                  onChanged: (value) {
                    isCompleted = value ?? false;
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate() &&
                  selectedCategoryId != null) {
                final success = await taskController.updateTask(
                  task.id!,
                  titleController.text,
                  descriptionController.text,
                  selectedCategoryId!,
                  isCompleted,
                );
                if (success) {
                  Get.back();
                }
              }
            },
            child: Text('edit'.tr),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int taskId) {
    Get.dialog(
      AlertDialog(
        title: Text('delete_task'.tr),
        content: Text('are_you_delete_task'.tr),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final success = await taskController.deleteTask(taskId);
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
