import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_db/controllers/hive_service.dart';

class LocaleController extends GetxController {
  final Rx<Locale> currentLocale = const Locale('ar', 'SA').obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLanguage();
    });
  }

  void _loadLanguage() {
    try {
      final savedLang = HiveService.getLanguage();
      if (savedLang.isNotEmpty) {
        currentLocale.value =
            savedLang == 'ar'
                ? const Locale('ar', 'SA')
                : const Locale('en', 'US');
        Get.updateLocale(currentLocale.value);
      }
    } catch (e) {
      print('Error loading language: $e');
    }
  }

  Future<void> changeLanguage(String langCode) async {
    Locale newLocale =
        langCode == 'ar' ? const Locale('ar', 'SA') : const Locale('en', 'US');

    currentLocale.value = newLocale;
    await HiveService.updateSettings(language: langCode);
    Get.updateLocale(newLocale);
  }

  bool get isArabic => currentLocale.value.languageCode == 'ar';
}
