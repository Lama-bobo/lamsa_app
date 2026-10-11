import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource local;
  SettingsRepositoryImpl(this.local);

  @override
  Future<AppSettings> getSettings() async => local.read();

  @override
  Future<void> saveSettings(AppSettings settings) => local.write(settings);
}