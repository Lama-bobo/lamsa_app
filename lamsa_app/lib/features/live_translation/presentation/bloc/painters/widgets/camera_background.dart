import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';

/// معاينة الكاميرا بملء الشاشة، مع خلفية بديلة إذا لم تتوفر كاميرا (محاكي/رفض الإذن).
///
/// إذا مُرِّر [controller] (من مستودع التتبع الحقيقي) تعرضه فقط دون إدارة الكاميرا؛
/// وإلا تفتح الكاميرا بنفسها للعرض فقط (وضع المحاكاة).
class CameraBackground extends StatefulWidget {
  const CameraBackground({super.key, this.controller, this.failed});

  final ValueListenable<CameraController?>? controller;
  final ValueListenable<bool>? failed;

  @override
  State<CameraBackground> createState() => _CameraBackgroundState();
}

class _CameraBackgroundState extends State<CameraBackground>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _initFailed = false;

  bool get _external => widget.controller != null;

  @override
  void initState() {
    super.initState();
    if (_external) return;
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _markFailed();
        return;
      }
      final description = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        description,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _initFailed = false;
      });
    } catch (_) {
      _markFailed();
    }
  }

  void _markFailed() {
    if (mounted) setState(() => _initFailed = true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (state == AppLifecycleState.inactive) {
      if (controller == null) return;
      setState(() => _controller = null);
      WidgetsBinding.instance
          .addPostFrameCallback((_) => controller.dispose());
    } else if (state == AppLifecycleState.resumed && _controller == null) {
      _initializeCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    final external = widget.controller;
    if (external != null) {
      return ValueListenableBuilder<CameraController?>(
        valueListenable: external,
        builder: (context, controller, _) => ValueListenableBuilder<bool>(
          valueListenable: widget.failed ?? const AlwaysStoppedAnimation<bool>(false),
          builder: (context, failed, _) => _buildPreview(controller, failed),
        ),
      );
    }
    return _buildPreview(_controller, _initFailed);
  }

  Widget _buildPreview(CameraController? controller, bool failed) {
    final previewSize = controller?.value.previewSize;

    if (controller == null ||
        !controller.value.isInitialized ||
        previewSize == null) {
      return _FallbackBackground(failed: failed);
    }

    // previewSize بوضع أفقي؛ نبدّل العرض والارتفاع للوضع الرأسي مع BoxFit.cover.
    return ClipRect(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: previewSize.height,
            height: previewSize.width,
            child: CameraPreview(controller),
          ),
        ),
      ),
    );
  }
}

class _FallbackBackground extends StatelessWidget {
  const _FallbackBackground({required this.failed});

  final bool failed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background, AppColors.backgroundDeep],
        ),
      ),
      alignment: Alignment.center,
      child: failed
          ? Text(
              'وضع المحاكاة: الكاميرا غير متاحة',
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            )
          : null,
    );
  }
}