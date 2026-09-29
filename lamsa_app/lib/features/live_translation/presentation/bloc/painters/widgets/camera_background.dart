import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';

/// معاينة الكاميرا بملء الشاشة، مع خلفية بديلة إذا لم تتوفر كاميرا (محاكي/رفض الإذن).
class CameraBackground extends StatefulWidget {
  const CameraBackground({super.key});

  @override
  State<CameraBackground> createState() => _CameraBackgroundState();
}

class _CameraBackgroundState extends State<CameraBackground>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _initFailed = false;

  @override
  void initState() {
    super.initState();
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
    final controller = _controller;
    final previewSize = controller?.value.previewSize;

    if (controller == null ||
        !controller.value.isInitialized ||
        previewSize == null) {
      return _FallbackBackground(failed: _initFailed);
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