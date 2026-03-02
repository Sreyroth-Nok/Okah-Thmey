import 'package:flutter/material.dart';
import 'package:okah_thmey/services/settings_service.dart';
import 'package:okah_thmey/services/localization_service.dart';
import 'package:okah_thmey/services/translation_service.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/utils/alert_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: Text(TranslationService.translate('settings')),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSection(
              title: 'APPEARANCE',
              children: [
                _buildSettingTile(
                  icon: Icons.palette_rounded,
                  title: TranslationService.translate('theme'),
                  subtitle: SettingsService.getThemeModeText(),
                  onTap: () => _showThemeDialog(context),
                  color: Colors.blue,
                ),
                _buildSettingTile(
                  icon: Icons.language_rounded,
                  title: TranslationService.translate('language'),
                  subtitle: LocalizationService.getLanguageName(LocalizationService.currentLocale),
                  onTap: () => _showLanguageDialog(context),
                  color: Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildSection(
              title: 'NOTIFICATIONS',
              children: [
                _buildSwitchTile(
                  icon: Icons.mail_rounded,
                  title: TranslationService.translate('emailNotifications'),
                  subtitle: 'Receive updates via email',
                  value: SettingsService.emailNotifications,
                  onChanged: (value) {
                    SettingsService.setEmailNotifications(value);
                    AlertService.showSuccess(context, 'Email notifications ${value ? 'enabled' : 'disabled'}');
                    setState(() {});
                  },
                  color: Colors.orange,
                ),
                _buildSwitchTile(
                  icon: Icons.notifications_rounded,
                  title: TranslationService.translate('pushNotifications'),
                  subtitle: 'Receive push notifications',
                  value: SettingsService.pushNotifications,
                  onChanged: (value) {
                    SettingsService.setPushNotifications(value);
                    AlertService.showSuccess(context, 'Push notifications ${value ? 'enabled' : 'disabled'}');
                    setState(() {});
                  },
                  color: Colors.purple,
                ),
                _buildSwitchTile(
                  icon: Icons.bolt_rounded,
                  title: TranslationService.translate('jobAlerts'),
                  subtitle: 'Get notified about new jobs',
                  value: SettingsService.jobAlerts,
                  onChanged: (value) {
                    SettingsService.setJobAlerts(value);
                    AlertService.showSuccess(context, 'Job alerts ${value ? 'enabled' : 'disabled'}');
                    setState(() {});
                  },
                  color: Colors.amber,
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildSection(
              title: 'ABOUT',
              children: [
                _buildSettingTile(
                  icon: Icons.info_rounded,
                  title: TranslationService.translate('appVersion'),
                  subtitle: '1.0.0 (Premium)',
                  onTap: null,
                  color: Colors.teal,
                ),
                _buildSettingTile(
                  icon: Icons.gavel_rounded,
                  title: TranslationService.translate('termsOfService'),
                  subtitle: 'Read our terms',
                  onTap: () => _showInfoDialog(context, 'Terms of Service', 
                    'By using this app, you agree to our terms and conditions...'),
                  color: Colors.blueGrey,
                ),
                _buildSettingTile(
                  icon: Icons.security_rounded,
                  title: TranslationService.translate('privacyPolicy'),
                  subtitle: 'How we handle your data',
                  onTap: () => _showInfoDialog(context, 'Privacy Policy', 
                    'We value your privacy. Your data is stored securely...'),
                  color: Colors.indigo,
                ),
              ],
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 32, bottom: 12),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: AppTheme.neutralLightGray,
              letterSpacing: 1.5,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppTheme.neutralDark.withValues(alpha: 0.04),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: AppTheme.borderSubtle.withValues(alpha: 0.5)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    required Color color,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: color,
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppTheme.neutralDark,
          letterSpacing: -0.3,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 13,
          color: AppTheme.neutralGray,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: onTap != null
          ? const Icon(
              Icons.chevron_right_rounded,
              size: 24,
              color: AppTheme.neutralLightGray,
            )
          : null,
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color color,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          icon,
          color: color,
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppTheme.neutralDark,
          letterSpacing: -0.3,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 13,
          color: AppTheme.neutralGray,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: AppTheme.primaryBlue.withOpacity(0.2),
        activeColor: AppTheme.primaryBlue,
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(TranslationService.translate('theme')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption(context, 'System', ThemeMode.system),
            _buildThemeOption(context, 'Light', ThemeMode.light),
            _buildThemeOption(context, 'Dark', ThemeMode.dark),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(TranslationService.translate('language')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(context, 'English', LocalizationService.englishLocale),
            _buildLanguageOption(context, 'Khmer', LocalizationService.khmerLocale),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, String title, Locale locale) {
    final isSelected = LocalizationService.currentLocale.languageCode == locale.languageCode;
    return ListTile(
      title: Text(title),
      trailing: isSelected
          ? const Icon(Icons.check, color: Color(0xFF2563eb))
          : null,
      onTap: () async {
        await LocalizationService.setLocale(locale);
        if (context.mounted) {
          Navigator.pop(context);
        }
      },
    );
  }

  void _restartApp(BuildContext context) {
    // Show dialog to restart app
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart Required'),
        content: const Text('Please restart the app to apply language changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(BuildContext context, String title, ThemeMode mode) {
    final isSelected = SettingsService.themeMode == mode;
    return ListTile(
      title: Text(title),
      trailing: isSelected
          ? const Icon(Icons.check, color: Color(0xFF2563eb))
          : null,
      onTap: () {
        SettingsService.setThemeMode(mode);
        Navigator.pop(context);
        setState(() {});
      },
    );
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
