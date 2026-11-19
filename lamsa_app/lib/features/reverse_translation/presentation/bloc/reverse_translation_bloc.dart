import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lamsa_app/features/reverse_translation/domain/entities/speech_recognition_result.dart';
import 'package:lamsa_app/features/reverse_translation/domain/repositories/speech_recognition_repository.dart';
import 'package:lamsa_app/features/settings/domain/repositories/settings_repository.dart';
part 'reverse_translation_event.dart';
part 'reverse_translation_state.dart';

class ReverseTranslationBloc
    extends Bloc<ReverseTranslationEvent, ReverseTranslationState> {
   ReverseTranslationBloc({
    required SpeechRecognitionRepository repository,
    required SettingsRepository settings,
    FlutterTts? tts,
  })  : _repository = repository,
        _settings = settings,
        _tts = tts ?? FlutterTts(),
        super(const ReverseTranslationState()) {
    on<ReverseTranslationMicToggled>(_onMicToggled);
    on<ReverseTranslationSpeechResultReceived>(_onSpeechResultReceived);
    on<ReverseTranslationSpeedChanged>(_onSpeedChanged);
        on<ReverseTranslationListeningEnded>((event, emit) {
      if (state.isListening) {
        emit(state.copyWith(listeningStatus: ReverseListeningStatus.idle));
      }
    });
    on<ReverseTranslationReplayRequested>(_onReplayRequested);
    on<ReverseTranslationSpeakRequested>(_onSpeakRequested);
    on<ReverseTranslationSpeakingChanged>(_onSpeakingChanged);

    unawaited(_configureTts());
  }

  final SpeechRecognitionRepository _repository;
  final SettingsRepository _settings;
  final FlutterTts _tts;
  StreamSubscription<SpeechRecognitionResult>? _subscription;

  Future<void> _configureTts() async {
    try {
      await _tts.setLanguage('ar-SA');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      _tts.setStartHandler(_onTtsStart);
      _tts.setCompletionHandler(_onTtsStop);
      _tts.setCancelHandler(_onTtsStop);
      _tts.setErrorHandler((_) => _onTtsStop());
    } catch (_) {
      // بعض المحاكيات لا تحتوي محرك نطق عربي؛ الشاشة تعمل بدون النطق.
    }
  }

  void _onTtsStart() {
    if (!isClosed) {
      add(const ReverseTranslationSpeakingChanged(isSpeaking: true));
    }
  }

  void _onTtsStop() {
    if (!isClosed) {
      add(const ReverseTranslationSpeakingChanged(isSpeaking: false));
    }
  }

  Future<void> _onMicToggled(
    ReverseTranslationMicToggled event,
    Emitter<ReverseTranslationState> emit,
  ) async {
    if (state.isListening) {
      await _subscription?.cancel();
      await _repository.stopListening();
      emit(state.copyWith(listeningStatus: ReverseListeningStatus.idle));
      return;
    }

    await _subscription?.cancel();
    emit(
      state.copyWith(
        listeningStatus: ReverseListeningStatus.listening,
        liveText: '',
      ),
    );
        _subscription = _repository.startListening().listen(
      (result) => add(ReverseTranslationSpeechResultReceived(result)),
      onDone: () {
        if (!isClosed) add(const ReverseTranslationListeningEnded());
      },
    );}

  void _onSpeechResultReceived(
    ReverseTranslationSpeechResultReceived event,
    Emitter<ReverseTranslationState> emit,
  ) {
    final result = event.result;

    if (result.isFinal) {
      emit(
        state.copyWith(
          listeningStatus: ReverseListeningStatus.idle,
          liveText: '',
          recognizedText: result.text,
          replayTick: state.replayTick + 1,
        ),
      );
    } else {
      emit(state.copyWith(liveText: result.text));
    }
  }

  void _onSpeedChanged(
    ReverseTranslationSpeedChanged event,
    Emitter<ReverseTranslationState> emit,
  ) {
    emit(state.copyWith(speed: event.speed));
  }

  void _onReplayRequested(
    ReverseTranslationReplayRequested event,
    Emitter<ReverseTranslationState> emit,
  ) {
    if (state.recognizedText.isEmpty) return;
    emit(state.copyWith(replayTick: state.replayTick + 1));
  }

  Future<void> _onSpeakRequested(
    ReverseTranslationSpeakRequested event,
    Emitter<ReverseTranslationState> emit,
  ) async {
    final text = state.recognizedText.trim();
    if (text.isEmpty) return;

    try {
      // تطبيق سرعة النطق من الإعدادات (1.0 = العادية → 0.45 لمحرك TTS)
      final settings = await _settings.getSettings();
      await _tts.setSpeechRate((0.45 * settings.speechRate).clamp(0.1, 1.0));
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      emit(state.copyWith(isSpeaking: false));
    }
  }

  void _onSpeakingChanged(
    ReverseTranslationSpeakingChanged event,
    Emitter<ReverseTranslationState> emit,
  ) {
    emit(state.copyWith(isSpeaking: event.isSpeaking));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await _repository.stopListening();
    try {
      await _tts.stop();
    } catch (_) {
      // تجاهل أخطاء الإيقاف عند الإغلاق.
    }
    return super.close();
  }
}