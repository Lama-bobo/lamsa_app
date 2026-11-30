import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:lamsa_app/core/speech/domain/services/tts_service.dart';
import 'package:lamsa_app/core/speech/usecases/speech_usecases.dart';
import 'package:lamsa_app/features/dictionary/data/repositories/hive_sign_favorites_repository.dart';
import 'package:lamsa_app/features/dictionary/data/repositories/mock_sign_dictionary_repository.dart';
import 'package:lamsa_app/features/dictionary/presentation/bloc/dictionary_bloc.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/tracking_frame.dart';
import 'package:lamsa_app/features/live_translation/domain/repositories/hand_tracking_repository.dart';
import 'package:lamsa_app/features/live_translation/domain/services/gesture_recognizer.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/live_translation_bloc.dart';
import 'package:lamsa_app/features/reverse_translation/domain/entities/speech_recognition_result.dart';
import 'package:lamsa_app/features/reverse_translation/domain/repositories/speech_recognition_repository.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/bloc/reverse_translation_bloc.dart';
import 'package:lamsa_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:lamsa_app/features/settings/domain/entities/app_settings.dart';
import 'package:lamsa_app/features/settings/domain/repositories/settings_repository.dart';

class _Tts implements TtsService {
  String? text;
  void Function(bool)? onSpeaking;
  @override
  Future<void> speak(String text,
      {required double rate, void Function(bool)? onSpeaking}) async {
    this.text = text;
    this.onSpeaking = onSpeaking;
  }

  @override
  Future<void> stop() async {}
}

class _Settings implements SettingsRepository {
  @override
  Future<AppSettings> getSettings() async =>
      const AppSettings(hapticEnabled: false);
  @override
  Future<void> saveSettings(AppSettings settings) async {}
}

class _Hands implements HandTrackingRepository {
  @override
  Stream<TrackingFrame> watchFrames() => const Stream.empty();
}

class _Speech implements SpeechRecognitionRepository {
  @override
  Stream<SpeechRecognitionResult> startListening() => const Stream.empty();
  @override
  Future<void> stopListening() async {}
}

TrackingFrame _word(String? w) => TrackingFrame(
      landmarks: const [],
      handDetected: true,
      confidence: 0.9,
      recognizedPhrase: w,
    );

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late _Tts tts;
  late SpeakText speak;
  setUp(() {
    tts = _Tts();
    speak = SpeakText(tts: tts, settings: _Settings());
  });

  LiveTranslationBloc live() => LiveTranslationBloc(
      repository: _Hands(), settings: _Settings(), speakText: speak);

  test('الكلمات تتراكم في جملة والتكرار يُحسب', () async {
    final bloc = live();
    for (final w in ['مرحباً', null, 'سلام', 'سلام']) {
      bloc.add(LiveTranslationFrameReceived(_word(w)));
    }
    await _settle();
    expect(bloc.state.translatedText, 'مرحباً سلام سلام');
    expect(bloc.state.lastPhrase, 'سلام');
    expect(bloc.state.phraseCount, 3);
    bloc.add(const LiveTranslationTextCleared());
    await _settle();
    expect(bloc.state.translatedText, '');
    await bloc.close();
  });

  test('مؤشر النطق يتبع الجملة المنطوقة، ولا ينكسر بعد الإغلاق', () async {
    final bloc = live();
    bloc.add(LiveTranslationFrameReceived(_word('سلام')));
    bloc.add(const LiveTranslationSpeakRequested());
    await _settle();
    expect(tts.text, 'سلام');
    tts.onSpeaking!(true);
    await _settle();
    expect(bloc.state.isSpeaking, true);
    tts.onSpeaking!(false);
    await _settle();
    expect(bloc.state.isSpeaking, false);
    await bloc.close();
    tts.onSpeaking!(true);
  });

  test('تكرار نفس النص الصوتي يزيد العدّاد', () async {
    final bloc =
        ReverseTranslationBloc(repository: _Speech(), speakText: speak);
    for (var i = 0; i < 2; i++) {
      bloc.add(const ReverseTranslationSpeechResultReceived(
          SpeechRecognitionResult(text: 'نعم', isFinal: true)));
    }
    await _settle();
    expect(bloc.state.resultCount, 2);
    await bloc.close();
  });

  test('وميض لحظي في اليد لا يكرر الكلمة، واختفاؤها يسمح بالتكرار', () {
    // نصر: سبابة ووسطى ممدودتان.
    final pts = List.generate(21, (_) => const HandLandmark(x: .5, y: .8));
    void put(int i, double x, double y) => pts[i] = HandLandmark(x: x, y: y);
    put(9, .5, .5);
    put(6, .45, .5);
    put(8, .42, .3);
    put(10, .5, .5);
    put(12, .5, .28);
    expect(GestureRecognizer.classify(pts), 'victory');

    final r = GestureRecognizer(stableFrames: 2, lostFrames: 3);
    r.process(pts);
    expect(r.process(pts), isNotNull);
    r.handLost();
    r.process(pts);
    expect(r.process(pts), isNull);
    for (var i = 0; i < 3; i++) {
      r.handLost();
    }
    r.process(pts);
    expect(r.process(pts), isNotNull);
  });

  group('الحفظ', () {
    late Directory dir;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('lamsa_test');
      Hive.init(dir.path);
    });
    tearDown(() async {
      await Hive.close();
      dir.deleteSync(recursive: true);
    });

    test('مفضلة القاموس تبقى بعد إعادة فتح التطبيق', () async {
      Future<DictionaryBloc> open() async => DictionaryBloc(
            repository: const MockSignDictionaryRepository(),
            favorites: HiveSignFavoritesRepository(
                await Hive.openBox(HiveSignFavoritesRepository.boxName)),
          );
      final first = await open();
      first.add(const DictionaryFavoriteToggled('hello'));
      await _settle();
      await first.close();
      await Hive.close();

      final second = await open();
      second.add(const DictionaryStarted());
      final s = await second.stream.first;
      expect(s.favoriteIds, {'hello'});
      await second.close();
    });

    test('اسم المستخدم والوضع الفاتح يُحفظان', () async {
      final box = await Hive.openBox('s', bytes: Uint8List(0));
      final ds = SettingsLocalDataSource(box);
      expect(ds.read().userName, '');
      await ds.write(const AppSettings(userName: 'سارة', darkMode: false));
      expect(ds.read().userName, 'سارة');
      expect(ds.read().darkMode, false);
    });
  });
}
