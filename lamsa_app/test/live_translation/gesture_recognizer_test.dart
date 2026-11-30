import 'package:flutter_test/flutter_test.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';
import 'package:lamsa_app/features/live_translation/domain/services/gesture_recognizer.dart';

/// يد مفتوحة بترتيب MediaPipe (نفس وضعية المحاكاة).
const _open = [
  [0.50, 0.80],
  [0.42, 0.72], [0.35, 0.63], [0.30, 0.55], [0.26, 0.48],
  [0.42, 0.55], [0.41, 0.45], [0.405, 0.38], [0.40, 0.31],
  [0.50, 0.53], [0.50, 0.42], [0.50, 0.34], [0.50, 0.27],
  [0.58, 0.55], [0.59, 0.45], [0.595, 0.38], [0.60, 0.32],
  [0.65, 0.60], [0.68, 0.52], [0.70, 0.46], [0.715, 0.41],
];

List<HandLandmark> _hand({Set<int> folded = const {}, bool thumbFolded = false}) {
  final pts = [for (final p in _open) [...p]];
  // ثني الإصبع: نعيد طرفه ومفصله العلوي قرب قاعدته (أقرب للمعصم).
  for (final mcp in folded) {
    pts[mcp + 2] = [pts[mcp][0], pts[mcp][1] + 0.04];
    pts[mcp + 3] = [pts[mcp][0], pts[mcp][1] + 0.06];
  }
  if (thumbFolded) {
    pts[3] = [0.45, 0.62];
    pts[4] = [0.52, 0.62];
  }
  return [for (final p in pts) HandLandmark(x: p[0], y: p[1])];
}

void main() {
  group('GestureRecognizer.classify', () {
    test('اليد المفتوحة = مرحباً', () {
      expect(GestureRecognizer.classify(_hand()), 'open_palm');
    });

    test('علامة النصر (سبابة + وسطى)', () {
      expect(
        GestureRecognizer.classify(_hand(folded: {13, 17}, thumbFolded: true)),
        'victory',
      );
    });

    test('السبابة فقط = انتظر', () {
      expect(
        GestureRecognizer.classify(
            _hand(folded: {9, 13, 17}, thumbFolded: true)),
        'point_up',
      );
    });

    test('قبضة مغلقة', () {
      expect(
        GestureRecognizer.classify(
            _hand(folded: {5, 9, 13, 17}, thumbFolded: true)),
        'fist',
      );
    });

    test('أحبك (إبهام + سبابة + خنصر)', () {
      expect(GestureRecognizer.classify(_hand(folded: {9, 13})), 'love');
    });

    test('عدد نقاط خاطئ = لا شيء', () {
      expect(GestureRecognizer.classify(const []), isNull);
    });
  });

  group('GestureRecognizer.process', () {
    test('يُطلق الإيماءة بعد ثباتها فقط ولا يكررها', () {
      final r = GestureRecognizer(stableFrames: 3);
      final hand = _hand();
      expect(r.process(hand), isNull);
      expect(r.process(hand), isNull);
      expect(r.process(hand)?.phrase, 'مرحباً');
      for (var i = 0; i < 10; i++) {
        expect(r.process(hand), isNull);
      }
    });

    test('يعيد الإطلاق بعد اختفاء اليد', () {
      final r = GestureRecognizer(stableFrames: 2);
      final hand = _hand();
      r.process(hand);
      expect(r.process(hand), isNotNull);
      r.process(const []); // اختفت اليد
      r.process(hand);
      expect(r.process(hand)?.id, 'open_palm');
    });
  });
}
