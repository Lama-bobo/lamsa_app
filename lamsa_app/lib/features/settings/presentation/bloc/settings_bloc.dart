import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/settings_usecases.dart';

// ---------- Events ----------
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

/// عند بدء التشغيل: قراءة الإعدادات من Hive
class SettingsStarted extends SettingsEvent {
  const SettingsStarted();
}

/// أثناء سحب السلايدر (تحديث الواجهة فقط)
class SettingsSpeechRateChanged extends SettingsEvent {
  final double value;
  const SettingsSpeechRateChanged(this.value);
  @override
  List<Object?> get props => [value];
}

/// عند ترك السلايدر (حفظ في Hive، ويُطبَّق عند النطق التالي)
class SettingsSpeechRateCommitted extends SettingsEvent {
  const SettingsSpeechRateCommitted();
}

class SettingsDarkModeToggled extends SettingsEvent {
  final bool value;
  const SettingsDarkModeToggled(this.value);
  @override
  List<Object?> get props => [value];
}

class SettingsHapticToggled extends SettingsEvent {
  final bool value;
  const SettingsHapticToggled(this.value);
  @override
  List<Object?> get props => [value];
}

class SettingsUserNameChanged extends SettingsEvent {
  final String value;
  const SettingsUserNameChanged(this.value);
  @override
  List<Object?> get props => [value];
}

class SettingsHighContrastToggled extends SettingsEvent {
  final bool value;
  const SettingsHighContrastToggled(this.value);
  @override
  List<Object?> get props => [value];
}

// ---------- State ----------
class SettingsState extends Equatable {
  final AppSettings settings;
  final bool loaded;
  const SettingsState({this.settings = const AppSettings(), this.loaded = false});

  @override
  List<Object?> get props => [settings, loaded];
}

// ---------- Bloc ----------
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetSettings getSettings;
  final SaveSettings saveSettings;

  SettingsBloc({
    required this.getSettings,
    required this.saveSettings,
    AppSettings initial = const AppSettings(),
  }) : super(SettingsState(settings: initial)) {
    on<SettingsStarted>(_onStarted);
    on<SettingsSpeechRateChanged>(_onRateChanged);
    on<SettingsSpeechRateCommitted>(_onRateCommitted);
    on<SettingsUserNameChanged>((e, emit) =>
        _saveAndEmit(emit, state.settings.copyWith(userName: e.value.trim())));
    on<SettingsDarkModeToggled>(
        (e, emit) => _saveAndEmit(emit, state.settings.copyWith(darkMode: e.value)));
    on<SettingsHapticToggled>(
        (e, emit) => _saveAndEmit(emit, state.settings.copyWith(hapticEnabled: e.value)));
    on<SettingsHighContrastToggled>(
        (e, emit) => _saveAndEmit(emit, state.settings.copyWith(highContrast: e.value)));
  }

  Future<void> _onStarted(SettingsStarted e, Emitter<SettingsState> emit) async {
    final s = await getSettings(); // قراءة من Hive
    emit(SettingsState(settings: s, loaded: true));
  }

  void _onRateChanged(SettingsSpeechRateChanged e, Emitter<SettingsState> emit) {
    final v = e.value.clamp(AppSettings.minSpeechRate, AppSettings.maxSpeechRate);
    emit(SettingsState(settings: state.settings.copyWith(speechRate: v), loaded: true));
  }

  Future<void> _onRateCommitted(
      SettingsSpeechRateCommitted e, Emitter<SettingsState> emit) async {
    await saveSettings(state.settings); // كتابة في Hive
  }

  Future<void> _saveAndEmit(Emitter<SettingsState> emit, AppSettings s) async {
    emit(SettingsState(settings: s, loaded: true));
    await saveSettings(s); // كتابة في Hive
  }
}
