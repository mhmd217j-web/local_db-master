import 'package:hive_flutter/hive_flutter.dart';
import 'package:local_db/models/settings_model.dart';

class HiveService {
  static const String settingsBox = 'settings_box';
  static const String settingsKey = 'app_settings';

  static bool _isInitialized = false;
  static Box<SettingsModel>? _settingsBox;

  static Future<void> init() async {
    if (_isInitialized) return;

    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(SettingsModelAdapter());
    }

    _settingsBox = await Hive.openBox<SettingsModel>(settingsBox);
    _isInitialized = true;
  }

  static void _checkInitialization() {
    if (!_isInitialized || _settingsBox == null) {
      throw Exception('HiveService not initialized. Call init() first.');
    }
  }

  static Box<SettingsModel> _getSettingsBox() {
    _checkInitialization();
    return _settingsBox!;
  }

  static Future<void> saveSettings(SettingsModel settings) async {
    final box = _getSettingsBox();
    await box.put(settingsKey, settings);
  }

  static SettingsModel getSettings() {
    final box = _getSettingsBox();
    return box.get(settingsKey) ?? SettingsModel();
  }

  static Future<void> updateSettings({
    bool? isDarkMode,
    String? language,
  }) async {
    final settings = getSettings();

    if (isDarkMode != null) {
      settings.isDarkMode = isDarkMode;
    }

    if (language != null) {
      settings.language = language;
    }

    await saveSettings(settings);
  }

  static bool getIsDarkMode() {
    return getSettings().isDarkMode;
  }

  static String getLanguage() {
    return getSettings().language;
  }

  static Future<void> close() async {
    _isInitialized = false;
    _settingsBox = null;
    await Hive.close();
  }
}
