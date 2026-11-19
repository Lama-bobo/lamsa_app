import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/features/live_translation/domain/entities/hand_landmark.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/live_translation_bloc.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/hand_skeleton_painter.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/camera_background.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/circle_action_button.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/hand_detection_chip.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/live_top_bar.dart';
import 'package:lamsa_app/features/live_translation/presentation/bloc/painters/widgets/translation_card.dart';
import 'package:lamsa_app/core/constants/app_dimens.dart';
import 'package:lamsa_app/features/history/domain/entities/history_item.dart';
import 'package:lamsa_app/features/history/presentation/bloc/history_bloc.dart';
class LiveTranslationScreen extends StatelessWidget {
  const LiveTranslationScreen({super.key});

  @override
  Widget build(BuildContext context) {
        return BlocListener<LiveTranslationBloc, LiveTranslationState>(
      listenWhen: (prev, curr) =>
          prev.translatedText != curr.translatedText &&
          curr.translatedText.trim().isNotEmpty,
      listener: (context, state) {
        context.read<HistoryBloc>().add(
              HistoryItemAdded(
                text: state.translatedText,
                type: TranslationType.signToText,
              ),
            );
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CameraBackground(),
          const _ScrimOverlay(),
          BlocSelector<LiveTranslationBloc, LiveTranslationState,
              List<HandLandmark>>(
            selector: (state) => state.landmarks,
            builder: (context, landmarks) {
              return RepaintBoundary(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: HandSkeletonPainter(landmarks: landmarks),
                ),
              );
            },
          ),
          SafeArea(
            child: Column(
              children: [
                const LiveTopBar(),
                const SizedBox(height: 4),
                BlocSelector<LiveTranslationBloc, LiveTranslationState, bool>(
                  selector: (state) => state.handDetected,
                  builder: (context, detected) =>
                      HandDetectionChip(visible: detected),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: BlocBuilder<LiveTranslationBloc,
                      LiveTranslationState>(
                    buildWhen: (previous, current) =>
                        previous.translatedText != current.translatedText ||
                        previous.confidence != current.confidence,
                    builder: (context, state) => TranslationCard(
                      text: state.translatedText,
                      confidence: state.confidence,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                                const _ControlsRow(),
                const SizedBox(height: AppDimens.bottomNavReservedSpace),
              ],
            ),
          ),
              ],
      ),
      ),
    );
  }
}
class _ScrimOverlay extends StatelessWidget {
  const _ScrimOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withAlpha(140),
              Colors.transparent,
              Colors.transparent,
              Colors.black.withAlpha(180),
            ],
            stops: const [0.0, 0.25, 0.55, 1.0],
          ),
        ),
      ),
    );
  }
}

class _ControlsRow extends StatelessWidget {
  const _ControlsRow();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LiveTranslationBloc>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        BlocSelector<LiveTranslationBloc, LiveTranslationState, bool>(
          selector: (state) => state.isSpeaking,
          builder: (context, isSpeaking) => CircleActionButton(
            icon: Icons.volume_up_rounded,
            tooltip: 'نطق الترجمة',
            isPrimary: true,
            size: 64,
            accentColor: isSpeaking ? AppColors.orange : AppColors.cyan,
            onPressed: () => bloc.add(const LiveTranslationSpeakRequested()),
          ),
        ),
        const SizedBox(width: 16),
        CircleActionButton(
          icon: Icons.delete_outline_rounded,
          tooltip: 'مسح النص',
          onPressed: () => bloc.add(const LiveTranslationTextCleared()),
        ),
        const SizedBox(width: 16),
        CircleActionButton(
          icon: Icons.refresh_rounded,
          tooltip: 'إعادة تهيئة الجلسة',
          onPressed: () => bloc.add(const LiveTranslationSessionReset()),
        ),
      ],
    );
  }
}