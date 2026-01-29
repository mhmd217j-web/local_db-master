import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_db/controllers/hive_service.dart';

class ThemeController extends GetxController {
  final RxBool isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTheme();
    });
  }

  void _loadTheme() {
    try {
      isDarkMode.value = HiveService.getIsDarkMode();
      Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    } catch (e) {
      print('Error loading theme: $e');
    }
  }

  Future<void> toggleTheme() async {
    isDarkMode.value = !isDarkMode.value;
    await HiveService.updateSettings(isDarkMode: isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  ThemeMode get currentTheme =>
      isDarkMode.value ? ThemeMode.dark : ThemeMode.light;
}
