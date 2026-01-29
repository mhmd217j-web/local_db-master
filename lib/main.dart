import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_db/controllers/locale_controller.dart';
import 'package:local_db/controllers/theme_controller.dart';
import 'package:local_db/helpers/app_pages.dart';
import 'package:local_db/helpers/routes.dart';
import 'package:local_db/helpers/themes.dart';
import 'package:local_db/helpers/translations.dart';
import 'package:local_db/controllers/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveService.init();

  Get.put(ThemeController(), permanent: true);
  Get.put(LocaleController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    final localeController = Get.find<LocaleController>();

    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Task Manager',
        theme: AppThemes.lightTheme,
        darkTheme: AppThemes.darkTheme,
        themeMode: themeController.currentTheme,
        translations: AppTranslations(),
        locale: localeController.currentLocale.value,
        fallbackLocale: const Locale('ar', 'SA'),
        initialRoute: AppRoutes.TASK,
        getPages: AppPages.pages,
      ),
    );
  }
}
