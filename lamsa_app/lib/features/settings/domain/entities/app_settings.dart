import 'package:equatable/equatable.dart';

class AppSettings extends Equatable {
  static const double minSpeechRate = 0.5;
  static const double maxSpeechRate = 1.5;
  static const int maxUserNameLength = 30;

  /// 1.0 = السرعة العادية
  final double speechRate;
  final bool darkMode;
  final bool hapticEnabled;
  final bool highContrast;
  final String userName;

  const AppSettings({
    this.speechRate = 1.0,
    this.darkMode = true,
    this.hapticEnabled = true,
    this.highContrast = false,
    this.userName = '',
  });

  AppSettings copyWith({
    double? speechRate,
    bool? darkMode,
    bool? hapticEnabled,
    bool? highContrast,
    String? userName,
  }) =>
      AppSettings(
        speechRate: speechRate ?? this.speechRate,
        darkMode: darkMode ?? this.darkMode,
        hapticEnabled: hapticEnabled ?? this.hapticEnabled,
        highContrast: highContrast ?? this.highContrast,
        userName: userName ?? this.userName,
      );

  @override
  List<Object?> get props => [speechRate, darkMode, hapticEnabled, highContrast, userName];
}