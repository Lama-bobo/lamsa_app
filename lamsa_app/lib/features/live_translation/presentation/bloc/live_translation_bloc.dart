import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamsa_app/core/speech/usecases/speech_usecases.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/tracking_frame.dart';
import 'package:lamsa_app/features/live_translation/domain/repositories/hand_tracking_repository.dart';
import 'package:vibration/vibration.dart';
import 'package:lamsa_app/features/settings/domain/repositories/settings_repository.dart';
part 'live_translation_event.dart';
part 'live_translation_state.dart';

class LiveTranslationBloc
    extends Bloc<LiveTranslationEvent, LiveTranslationState> {
   LiveTranslationBloc({
    required HandTrackingRepository repository,
    required SettingsRepository settings,
    required SpeakText speakText,
  })  : _repository = repository,
        _settings = settings,
        _speakText = speakText,
        super(const LiveTranslationState()) {
    on<LiveTranslationStarted>(_onStarted);
    on<LiveTranslationStopped>(_onStopped);
    on<LiveTranslationFrameReceived>(_onFrameReceived);
    on<LiveTranslationTextCleared>(_onTextCleared);
    on<LiveTranslationSpeakRequested>(_onSpeakRequested);
    on<LiveTranslationSpeakingChanged>(_onSpeakingChanged);
    on<LiveTranslationSessionReset>(_onSessionReset);
  }

  final HandTrackingRepository _repository;
  final SettingsRepository _settings;
  final SpeakText _speakText;
  StreamSubscription<TrackingFrame>? _subscription;

  void _startListening() {
    _subscription?.cancel();
    _subscription = _repository
        .watchFrames()
        .listen((frame) => add(LiveTranslationFrameReceived(frame)));
  }

  void _onStarted(
    LiveTranslationStarted event,
    Emitter<LiveTranslationState> emit,
  ) {
    if (state.status == LiveTranslationStatus.running) return;
    _startListening();
    emit(state.copyWith(status: LiveTranslationStatus.running));
  }

  Future<void> _onStopped(
    LiveTranslationStopped event,
    Emitter<LiveTranslationState> emit,
  ) async {
    await _subscription?.cancel();
    _subscription = null;
    emit(state.copyWith(
      status: LiveTranslationStatus.initial,
      landmarks: const [],
      handDetected: false,
    ));
  }

  void _onFrameReceived(
    LiveTranslationFrameReceived event,
    Emitter<LiveTranslationState> emit,
  ) {
    final frame = event.frame;
    final phrase = frame.recognizedPhrase;
    final hasNewPhrase = phrase != null && phrase.isNotEmpty;

    if (hasNewPhrase) {
      unawaited(_vibrateOnRecognition());
    }

    emit(
      state.copyWith(
        landmarks: frame.landmarks,
        handDetected: frame.handDetected,
        confidence: frame.confidence,
        sourceAspectRatio: frame.sourceAspectRatio,
        translatedText: hasNewPhrase
            ? '${state.translatedText} $phrase'.trim()
            : state.translatedText,
        lastPhrase: hasNewPhrase ? phrase : state.lastPhrase,
        phraseCount: state.phraseCount + (hasNewPhrase ? 1 : 0),
      ),
    );
  }

  void _onTextCleared(
    LiveTranslationTextCleared event,
    Emitter<LiveTranslationState> emit,
  ) {
    emit(state.copyWith(translatedText: ''));
  }

  Future<void> _onSpeakRequested(
    LiveTranslationSpeakRequested event,
    Emitter<LiveTranslationState> emit,
  ) async {
    final text = state.translatedText.trim();
    if (text.isEmpty) return;

    try {
      await _speakText(text, onSpeaking: (speaking) {
        if (!isClosed) {
          add(LiveTranslationSpeakingChanged(isSpeaking: speaking));
        }
      });
    } catch (_) {
      emit(state.copyWith(isSpeaking: false));
    }
  }

  void _onSpeakingChanged(
    LiveTranslationSpeakingChanged event,
    Emitter<LiveTranslationState> emit,
  ) {
    emit(state.copyWith(isSpeaking: event.isSpeaking));
  }

  Future<void> _onSessionReset(
    LiveTranslationSessionReset event,
    Emitter<LiveTranslationState> emit,
  ) async {
    await _subscription?.cancel();
    try {
      await _speakText.stop();
    } catch (_) {
      // تجاهل: لا يؤثر على إعادة التهيئة.
    }
    emit(const LiveTranslationState(status: LiveTranslationStatus.running));
    _startListening();
  }

   Future<void> _vibrateOnRecognition() async {
    try {
      final s = await _settings.getSettings();
      if (!s.hapticEnabled) return;
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: 40);
      }
    } catch (_) {
      // الاهتزاز غير متوفر على هذا الجهاز/المحاكي.
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    try {
      await _speakText.stop();
    } catch (_) {
      // تجاهل أخطاء الإيقاف عند الإغلاق.
    }
    return super.close();
  }
}