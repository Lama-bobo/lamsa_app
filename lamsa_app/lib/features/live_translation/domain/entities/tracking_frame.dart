import 'package:equatable/equatable.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';

/// إطار تتبع واحد: نقاط اليد + حالة الاكتشاف + الدقة + كلمة مُتعرَّف عليها (إن وُجدت).
class TrackingFrame extends Equatable {
  const TrackingFrame({
    required this.landmarks,
    required this.handDetected,
    required this.confidence,
    this.recognizedPhrase,
    this.sourceAspectRatio,
  });

  final List<HandLandmark> landmarks;
  final bool handDetected;
  final double confidence;
  final String? recognizedPhrase;

  /// نسبة عرض/ارتفاع صورة الكاميرا (بالوضع الرأسي) التي تنتمي لها الإحداثيات.
  /// null = الإحداثيات مُطبَّعة مباشرةً على الشاشة (كما في المحاكاة).
  /// تُستخدم لمطابقة الرسم مع معاينة الكاميرا المعروضة بـ BoxFit.cover.
  final double? sourceAspectRatio;

  @override
  List<Object?> get props => [
        landmarks,
        handDetected,
        confidence,
        recognizedPhrase,
        sourceAspectRatio,
      ];
}