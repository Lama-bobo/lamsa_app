import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/tracking_frame.dart';
import 'package:lamsa_app/features/live_translation/domain/repositories/hand_tracking_repository.dart';
import 'package:lamsa_app/features/live_translation/domain/services/gesture_recognizer.dart';

/// تتبع حقيقي لليد: كاميرا + MediaPipe Hand Landmarker (أندرويد فقط).
///
/// - يملك الـ [CameraController] ويعرضه عبر [controller] لتستخدمه المعاينة.
/// - الكاميرا تعمل فقط ما دام هناك مستمع لـ [watchFrames]،
///   وتتوقف تلقائياً عند خروج التطبيق للخلفية وتعود عند الرجوع.
class CameraHandTrackingRepository
    with WidgetsBindingObserver
    implements HandTrackingRepository {
  CameraHandTrackingRepository({
    this.frameInterval = const Duration(milliseconds: 66),
    GestureRecognizer? recognizer,
  }) : _recognizer = recognizer ?? GestureRecognizer();

  /// أقل فاصل بين إطارين يُرسَلان للنموذج (~15 إطار/ث) لتخفيف الحمل.
  final Duration frameInterval;
  final GestureRecognizer _recognizer;

  /// الكاميرا الحالية (null = غير جاهزة/متوقفة).
  final ValueNotifier<CameraController?> controller = ValueNotifier(null);

  /// true إذا فشل تشغيل الكاميرا أو النموذج (لعرض رسالة بديلة).
  final ValueNotifier<bool> failed = ValueNotifier(false);

  StreamController<TrackingFrame>? _frames;
  HandLandmarkerPlugin? _plugin;
  StreamSubscription<List<Hand>>? _handsSub;
  bool _starting = false;
  bool _active = false;
  int _lastSentMs = 0;
  int _sensorOrientation = 0;
  bool _isFront = true;
  double _aspect = 3 / 4;

  @override
  Stream<TrackingFrame> watchFrames() {
    _frames?.close();
    final frames = StreamController<TrackingFrame>(
      onListen: () {
        WidgetsBinding.instance.addObserver(this);
        unawaited(_start());
      },
      onCancel: () async {
        WidgetsBinding.instance.removeObserver(this);
        await _stop();
      },
    );
    _frames = frames;
    return frames.stream;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      unawaited(_stop());
    } else if (state == AppLifecycleState.resumed && _frames?.hasListener == true) {
      unawaited(_start());
    }
  }

  Future<void> _start() async {
    _active = true;
    if (_starting || controller.value != null) return;
    _starting = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw StateError('no camera');
      final description = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      _sensorOrientation = description.sensorOrientation;
      _isFront = description.lensDirection == CameraLensDirection.front;

      final cam = CameraController(
        description,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await cam.initialize();

      _plugin ??= HandLandmarkerPlugin.create(
        numHands: 1,
        minHandDetectionConfidence: 0.6,
        delegate: HandLandmarkerDelegate.gpu,
      );
      _handsSub ??= _plugin!.landmarkStream.listen(_onHands);

      // ربما طُلب الإيقاف أثناء التهيئة (خروج للخلفية/تبديل التبويب).
      if (!_active) {
        await cam.dispose();
        return;
      }
      await cam.startImageStream(_onImage);
      controller.value = cam;
      failed.value = false;
    } catch (e) {
      debugPrint('HandTracking start failed: $e');
      failed.value = true;
    } finally {
      _starting = false;
    }
  }

  Future<void> _stop() async {
    _active = false;
    final cam = controller.value;
    controller.value = null;
    _recognizer.reset();
    if (cam == null) return;
    try {
      if (cam.value.isStreamingImages) await cam.stopImageStream();
    } catch (_) {}
    await cam.dispose();
  }

  void _onImage(CameraImage image) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastSentMs < frameInterval.inMilliseconds) return;
    _lastSentMs = now;

    final rotated = _sensorOrientation % 180 != 0;
    _aspect = rotated
        ? image.height / image.width
        : image.width / image.height;
    try {
      _plugin?.processFrame(image, _sensorOrientation);
    } catch (e) {
      debugPrint('HandTracking processFrame failed: $e');
    }
  }

  void _onHands(List<Hand> hands) {
    final frames = _frames;
    if (frames == null || frames.isClosed || controller.value == null) return;

    if (hands.isEmpty || hands.first.landmarks.length != 21) {
      _recognizer.handLost();
      frames.add(const TrackingFrame(
        landmarks: [],
        handDetected: false,
        confidence: 0,
      ));
      return;
    }

    final landmarks = [
      for (final l in hands.first.landmarks) _toScreen(l.x, l.y, l.z),
    ];
    final gesture = _recognizer.process(landmarks, aspectRatio: _aspect);

    frames.add(TrackingFrame(
      landmarks: landmarks,
      handDetected: true,
      confidence: gesture?.confidence ?? 0.9,
      recognizedPhrase: gesture?.phrase,
      sourceAspectRatio: _aspect,
    ));
  }

  /// يحوّل إحداثيات صورة الحسّاس (غير مُدارة) إلى إحداثيات المعاينة الرأسية
  /// المُطبَّعة 0..1، بنفس تحويل مثال الحزمة (دوران الحسّاس + انعكاس الأمامية).
  HandLandmark _toScreen(double x, double y, double z) {
    var u = x - 0.5;
    var v = y - 0.5;
    if (_isFront) v = -v;
    final a = _sensorOrientation * math.pi / 180;
    final c = math.cos(a).roundToDouble();
    final s = math.sin(a).roundToDouble();
    return HandLandmark(
      x: 0.5 + (u * c - v * s),
      y: 0.5 + (u * s + v * c),
      z: z,
    );
  }

  /// يحرر الكاميرا والنموذج نهائياً.
  Future<void> dispose() async {
    await _frames?.close();
    await _stop();
    await _handsSub?.cancel();
    _plugin?.dispose();
    controller.dispose();
    failed.dispose();
  }
}
