import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class GetSettings {
  final SettingsRepository repo;
  const GetSettings(this.repo);
  Future<AppSettings> call() => repo.getSettings();
}

class SaveSettings {
  final SettingsRepository repo;
  const SaveSettings(this.repo);
  Future<void> call(AppSettings s) => repo.saveSettings(s);
}