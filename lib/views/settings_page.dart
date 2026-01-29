import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:local_db/controllers/locale_controller.dart';
import 'package:local_db/controllers/theme_controller.dart';

class SettingsPage extends StatelessWidget {
  SettingsPage({super.key});

  final ThemeController themeController = Get.find<ThemeController>();
  final LocaleController localeController = Get.find<LocaleController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: ListView(
        children: [
          _buildSectionHeader('style'.tr),

          Obx(
            () => SwitchListTile(
              title: Text('dark_mode'.tr),
              subtitle: Text('active_dark_mode'.tr),
              secondary: Icon(
                themeController.isDarkMode.value
                    ? Icons.dark_mode
                    : Icons.light_mode,
              ),
              value: themeController.isDarkMode.value,
              onChanged: (_) => themeController.toggleTheme(),
            ),
          ),

          const Divider(),

          _buildSectionHeader('language'.tr),

          Obx(
            () => RadioListTile<String>(
              title: const Text('العربية'),
              subtitle: const Text('Arabic'),
              secondary: const Icon(Icons.language),
              value: 'ar',
              groupValue: localeController.currentLocale.value.languageCode,
              onChanged: (value) {
                if (value != null) {
                  localeController.changeLanguage(value);
                }
              },
            ),
          ),

          Obx(
            () => RadioListTile<String>(
              title: const Text('English'),
              subtitle: const Text('الإنجليزية'),
              secondary: const Icon(Icons.language),
              value: 'en',
              groupValue: localeController.currentLocale.value.languageCode,
              onChanged: (value) {
                if (value != null) {
                  localeController.changeLanguage(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }
}
