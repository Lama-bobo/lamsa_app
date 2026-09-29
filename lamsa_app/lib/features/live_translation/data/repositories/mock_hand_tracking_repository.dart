import 'dart:math' as math;

import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/tracking_frame.dart';
import 'package:lamsa_app/features/live_translation/domain/repositories/hand_tracking_repository.dart';

/// محاكاة لتتبع اليد (21 نقطة) وللترجمة، لتشغيل الشاشة على المحاكي دون نماذج حقيقية.
class MockHandTrackingRepository implements HandTrackingRepository {
  const MockHandTrackingRepository({
    this.frameInterval = const Duration(milliseconds: 50),
  });

  final Duration frameInterval;

  static const List<String> _phrases = [
    'مرحباً، كيف حالك',
    'شكراً جزيلاً لك',
    'أحتاج مساعدة طبية',
    'أهلاً وسهلاً بك',
    'أين أقرب مستشفى؟',
  ];

  /// وضعية يد مفتوحة بترتيب MediaPipe: 0 المعصم، 1-4 الإبهام، 5-8 السبابة،
  /// 9-12 الوسطى، 13-16 البنصر، 17-20 الخنصر.
  static const List<List<double>> _basePose = [
    [0.50, 0.80],
    [0.42, 0.72], [0.35, 0.63], [0.30, 0.55], [0.26, 0.48],
    [0.42, 0.55], [0.41, 0.45], [0.405, 0.38], [0.40, 0.31],
    [0.50, 0.53], [0.50, 0.42], [0.50, 0.34], [0.50, 0.27],
    [0.58, 0.55], [0.59, 0.45], [0.595, 0.38], [0.60, 0.32],
    [0.65, 0.60], [0.68, 0.52], [0.70, 0.46], [0.715, 0.41],
  ];

  static const List<int> _fingertipIndices = [4, 8, 12, 16, 20];
  static const int _phraseEveryTicks = 80;
  static const int _cycleTicks = 400;
  static const int _handLostTicks = 20;

  @override
  Stream<TrackingFrame> watchFrames() {
    return Stream<TrackingFrame>.periodic(frameInterval, _buildFrame);
  }

  TrackingFrame _buildFrame(int tick) {
    final phase = tick % _cycleTicks;

    // فقدان اليد لثانية واحدة في نهاية كل دورة لاختبار حالة "لا توجد يد".
    if (phase >= _cycleTicks - _handLostTicks) {
      return const TrackingFrame(
        landmarks: [],
        handDetected: false,
        confidence: 0,
      );
    }

    final t = tick * frameInterval.inMilliseconds / 1000.0;
    final driftX = math.sin(t * 1.3) * 0.012;
    final driftY = math.cos(t * 0.9) * 0.010;

    final landmarks = List<HandLandmark>.generate(_basePose.length, (i) {
      final base = _basePose[i];
      final jitter = math.sin(t * 3 + i) * 0.004;
      final flex =
          _fingertipIndices.contains(i) ? math.sin(t * 2 + i) * 0.015 : 0.0;
      return HandLandmark(
        x: base[0] + driftX + jitter,
        y: base[1] + driftY + jitter + flex,
      );
    }, growable: false);

    final confidence = ((0.93 + 0.04 * math.sin(t * 0.8)) * 100).round() / 100;

    final isPhraseTick = tick % _phraseEveryTicks == 20;
    final phrase = isPhraseTick
        ? _phrases[(tick ~/ _phraseEveryTicks) % _phrases.length]
        : null;

    return TrackingFrame(
      landmarks: landmarks,
      handDetected: true,
      confidence: confidence,
      recognizedPhrase: phrase,
    );
  }
}