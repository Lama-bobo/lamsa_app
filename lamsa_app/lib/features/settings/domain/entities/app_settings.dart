import 'package:equatable/equatable.dart';

class AppSettings extends Equatable {
  static const double minSpeechRate = 0.5;
  static const double maxSpeechRate = 1.5;

  /// 1.0 = السرعة العادية
  final double speechRate;
  final bool darkMode;
  final bool hapticEnabled;
  final bool highContrast;

  const AppSettings({
    this.speechRate = 1.0,
    this.darkMode = true,
    this.hapticEnabled = true,
    this.highContrast = false,
  });

  AppSettings copyWith({
    double? speechRate,
    bool? darkMode,
    bool? hapticEnabled,
    bool? highContrast,
  }) =>
      AppSettings(
        speechRate: speechRate ?? this.speechRate,
        darkMode: darkMode ?? this.darkMode,
        hapticEnabled: hapticEnabled ?? this.hapticEnabled,
        highContrast: highContrast ?? this.highContrast,
      );

  @override
  List<Object?> get props => [speechRate, darkMode, hapticEnabled, highContrast];
}