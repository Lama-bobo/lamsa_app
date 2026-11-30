import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/glass_container.dart';

class MicInputCard extends StatefulWidget {
  const MicInputCard({
    super.key,
    required this.isListening,
    required this.liveText,
    required this.onMicTap,
  });

  final bool isListening;
  final String liveText;
  final VoidCallback onMicTap;

  @override
  State<MicInputCard> createState() => _MicInputCardState();
}

class _MicInputCardState extends State<MicInputCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isListening) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant MicInputCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening && !oldWidget.isListening) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isListening && oldWidget.isListening) {
      _pulseController
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasLiveText = widget.liveText.isNotEmpty;

    return GlassContainer(
      borderRadius: 26,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  hasLiveText ? widget.liveText : 'قل ما تريد ترجمته…',
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    color: hasLiveText
                        ? AppPalette.textPrimary
                        : AppPalette.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppPalette.green.withAlpha(35),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppPalette.green.withAlpha(110)),
                ),
                child: Text(
                  'جودة عالية',
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppPalette.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Semantics(
            button: true,
            label: widget.isListening ? 'إيقاف الاستماع' : 'ابدأ التحدث',
            child: GestureDetector(
              onTap: widget.onMicTap,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final t = _pulseController.value;
                  final glow = widget.isListening ? 0.35 + 0.4 * t : 0.0;
                  return Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.isListening
                          ? AppPalette.cyan
                          : AppPalette.glassFill,
                      border: Border.all(
                        color: widget.isListening
                            ? Colors.transparent
                            : AppPalette.glassBorder,
                      ),
                      boxShadow: widget.isListening
                          ? [
                              BoxShadow(
                                color: AppPalette.cyan
                                    .withAlpha((glow * 160).round()),
                                blurRadius: 18 + 14 * t,
                                spreadRadius: 2 + 6 * t,
                              ),
                            ]
                          : null,
                    ),
                    child: child,
                  );
                },
                child: Icon(
                  widget.isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                  color: widget.isListening
                      ? AppPalette.onAccent
                      : AppPalette.textPrimary,
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.isListening ? 'أستمع إليك…' : 'اضغط للتحدث',
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppPalette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}