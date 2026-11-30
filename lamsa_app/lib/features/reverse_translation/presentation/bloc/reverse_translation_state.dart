part of 'reverse_translation_bloc.dart';

enum ReverseListeningStatus { idle, listening }

enum PlaybackSpeed { normal, slow }

extension PlaybackSpeedX on PlaybackSpeed {
  double get multiplier => this == PlaybackSpeed.slow ? 0.5 : 1.0;
  String get label => this == PlaybackSpeed.slow ? '0.5x' : '1x';
}

class ReverseTranslationState extends Equatable {
  const ReverseTranslationState({
    this.listeningStatus = ReverseListeningStatus.idle,
    this.liveText = '',
    this.recognizedText = '',
    this.speed = PlaybackSpeed.normal,
    this.replayTick = 0,
    this.isSpeaking = false,
    this.resultCount = 0,
  });

  final ReverseListeningStatus listeningStatus;
  final String liveText;
  final String recognizedText;
  final PlaybackSpeed speed;
  final int replayTick;
  final bool isSpeaking;

  /// يزيد مع كل نتيجة جديدة، ليُسجَّل تكرار نفس النص أيضاً.
  final int resultCount;

  bool get isListening => listeningStatus == ReverseListeningStatus.listening;

  /// النص المعروض في بطاقة الإشارة: الجملة الجزئية أثناء الاستماع، أو آخر ترجمة مكتملة.
  String get displayPhrase => liveText.isNotEmpty ? liveText : recognizedText;

  ReverseTranslationState copyWith({
    ReverseListeningStatus? listeningStatus,
    String? liveText,
    String? recognizedText,
    PlaybackSpeed? speed,
    int? replayTick,
    bool? isSpeaking,
    int? resultCount,
  }) {
    return ReverseTranslationState(
      listeningStatus: listeningStatus ?? this.listeningStatus,
      liveText: liveText ?? this.liveText,
      recognizedText: recognizedText ?? this.recognizedText,
      speed: speed ?? this.speed,
      replayTick: replayTick ?? this.replayTick,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      resultCount: resultCount ?? this.resultCount,
    );
  }

  @override
  List<Object?> get props => [
        listeningStatus,
        liveText,
        recognizedText,
        speed,
        replayTick,
        resultCount,
        isSpeaking,
      ];
}