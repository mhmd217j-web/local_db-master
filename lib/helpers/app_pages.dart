import 'package:get/get.dart';
import 'package:local_db/helpers/routes.dart';
import 'package:local_db/views/category_list_page.dart';
import 'package:local_db/views/task_list_page.dart';
import 'package:local_db/views/settings_page.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.TASK, page: () => TaskPage()),
    GetPage(name: AppRoutes.CATEGORIES, page: () => CategoryListPage()),
    GetPage(name: AppRoutes.SETTINGS, page: () => SettingsPage()),
  ];
}
