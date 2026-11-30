import 'dart:math' as math;

import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';

/// إيماءة ثابتة مُتعرَّف عليها مع النص المقابل لها.
class RecognizedGesture {
  const RecognizedGesture(this.id, this.phrase, this.confidence);

  final String id;
  final String phrase;
  final double confidence;
}

/// مُصنِّف إيماءات ثابتة مبني على قواعد (أي الأصابع ممدودة).
///
/// ⚠️ هذا مُصنِّف مبدئي للتجربة، وليس ترجمة فعلية للغة الإشارة العربية.
/// الترجمة الحقيقية تحتاج نموذجاً مدرَّباً على بيانات إشارات (ثابتة ومتحركة).
///
/// يعمل على نقاط MediaPipe الـ21. يُطلق الإيماءة فقط إذا ثبتت عدة إطارات
/// متتالية، ولا يكررها حتى تتغير الإيماءة أو تختفي اليد.
class GestureRecognizer {
  GestureRecognizer({this.stableFrames = 8, this.lostFrames = 5});

  /// عدد الإطارات المتتالية المطلوبة لاعتماد الإيماءة (~0.5 ثانية عند 15 إطار/ث).
  final int stableFrames;

  /// عدد الإطارات بلا يد قبل السماح بتكرار نفس الإيماءة.
  final int lostFrames;

  String? _candidate;
  int _candidateCount = 0;
  String? _lastEmitted;

  static const Map<String, String> phrases = {
    'open_palm': 'مرحباً',
    'thumbs_up': 'ممتاز',
    'victory': 'سلام',
    'point_up': 'انتظر لحظة',
    'love': 'أحبك',
    'fist': 'نعم',
    'call': 'اتصل بي',
  };

  /// يعيد ضبط الحالة (مثلاً عند فقدان اليد).
  void reset() {
    _candidate = null;
    _candidateCount = 0;
    _lastEmitted = null;
    _lostCount = 0;
  }

  int _lostCount = 0;

  /// إطار بلا يد. لا نعيد الضبط إلا بعد [lostFrames] إطارات متتالية، حتى لا
  /// تتكرر الكلمة في الجملة بسبب وميض لحظي في الاكتشاف.
  void handLost() {
    if (++_lostCount >= lostFrames) reset();
  }

  /// يعالج إطاراً واحداً ويعيد إيماءة جديدة فقط عند ثباتها لأول مرة.
  ///
  /// [aspectRatio] = عرض الصورة ÷ ارتفاعها، لتصحيح المسافات بين المحورين.
  RecognizedGesture? process(
    List<HandLandmark> landmarks, {
    double aspectRatio = 1,
  }) {
    if (landmarks.length != 21) {
      reset();
      return null;
    }
    _lostCount = 0;

    final id = classify(landmarks, aspectRatio: aspectRatio);
    if (id == null) {
      _candidate = null;
      _candidateCount = 0;
      return null;
    }

    if (id == _candidate) {
      _candidateCount++;
    } else {
      _candidate = id;
      _candidateCount = 1;
    }

    if (_candidateCount == stableFrames && id != _lastEmitted) {
      _lastEmitted = id;
      return RecognizedGesture(id, phrases[id]!, 0.9);
    }
    return null;
  }

  /// يصنّف وضعية اليد الحالية بدون تثبيت زمني. يعيد null إذا لم تُطابق أي إيماءة.
  static String? classify(
    List<HandLandmark> landmarks, {
    double aspectRatio = 1,
  }) {
    if (landmarks.length != 21) return null;
    final p = [
      for (final l in landmarks) math.Point<double>(l.x * aspectRatio, l.y),
    ];

    // الإصبع ممدود إذا كان طرفه أبعد عن المعصم بوضوح من مفصله الأوسط.
    bool fingerExtended(int pip, int tip) =>
        p[0].distanceTo(p[tip]) > p[0].distanceTo(p[pip]) * 1.15;

    // الإبهام: ممدود إذا ابتعد طرفه عن قاعدة الخنصر أكثر من مفصله.
    final thumb = p[4].distanceTo(p[17]) > p[3].distanceTo(p[17]) * 1.12 &&
        p[4].distanceTo(p[5]) > p[2].distanceTo(p[5]) * 0.9;
    final index = fingerExtended(6, 8);
    final middle = fingerExtended(10, 12);
    final ring = fingerExtended(14, 16);
    final pinky = fingerExtended(18, 20);

    final palmSize = p[0].distanceTo(p[9]);
    final thumbPointsUp = p[0].y - p[4].y > palmSize * 0.5;

    if (thumb && index && middle && ring && pinky) return 'open_palm';
    if (!index && !middle && !ring && !pinky) {
      if (thumb && thumbPointsUp) return 'thumbs_up';
      if (!thumb) return 'fist';
      return null;
    }
    if (index && middle && !ring && !pinky) return 'victory';
    if (index && !middle && !ring && !pinky && !thumb) return 'point_up';
    if (thumb && index && !middle && !ring && pinky) return 'love';
    if (thumb && !index && !middle && !ring && pinky) return 'call';
    return null;
  }
}
