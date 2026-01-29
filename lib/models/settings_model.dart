import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 0)
class SettingsModel extends HiveObject {
  @HiveField(0)
  bool isDarkMode;

  @HiveField(1)
  String language;

  SettingsModel({
    this.isDarkMode = false,
    this.language = 'ar',
  });
}