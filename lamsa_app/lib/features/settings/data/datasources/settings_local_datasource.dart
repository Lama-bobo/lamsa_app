import 'package:hive/hive.dart';
import '../../domain/entities/app_settings.dart';

class SettingsLocalDataSource {
  static const boxName = 'settings_box';

  static const _kSpeechRate = 'speech_rate';
  static const _kDarkMode = 'dark_mode';
  static const _kHaptic = 'haptic_feedback';
  static const _kUserName = 'user_name';
  static const _kHighContrast = 'high_contrast';

  final Box _box;
  SettingsLocalDataSource(this._box);

  /// قراءة كل الإعدادات (مع القيم الافتراضية إذا لم تكن مخزّنة).
  AppSettings read() {
    const d = AppSettings();
    final rate = (_box.get(_kSpeechRate, defaultValue: d.speechRate) as num).toDouble();
    return AppSettings(
      speechRate: rate.clamp(AppSettings.minSpeechRate, AppSettings.maxSpeechRate),
      darkMode: _box.get(_kDarkMode, defaultValue: d.darkMode) as bool,
      hapticEnabled: _box.get(_kHaptic, defaultValue: d.hapticEnabled) as bool,
      highContrast: _box.get(_kHighContrast, defaultValue: d.highContrast) as bool,
      userName: _box.get(_kUserName, defaultValue: d.userName) as String,
    );
  }

  /// كتابة كل الإعدادات دفعة واحدة.
  Future<void> write(AppSettings s) => _box.putAll({
        _kSpeechRate: s.speechRate,
        _kDarkMode: s.darkMode,
        _kHaptic: s.hapticEnabled,
        _kHighContrast: s.highContrast,
        _kUserName: s.userName,
      });
}