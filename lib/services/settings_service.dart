import 'package:flutter/material.dart';

class SettingsService {
  static ThemeMode _themeMode = ThemeMode.system;
  static bool _emailNotifications = true;
  static bool _pushNotifications = true;
  static bool _jobAlerts = true;

  static ThemeMode get themeMode => _themeMode;
  static bool get emailNotifications => _emailNotifications;
  static bool get pushNotifications => _pushNotifications;
  static bool get jobAlerts => _jobAlerts;

  static void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
  }

  static void setEmailNotifications(bool value) {
    _emailNotifications = value;
  }

  static void setPushNotifications(bool value) {
    _pushNotifications = value;
  }

  static void setJobAlerts(bool value) {
    _jobAlerts = value;
  }

  static String getThemeModeText() {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }
}
