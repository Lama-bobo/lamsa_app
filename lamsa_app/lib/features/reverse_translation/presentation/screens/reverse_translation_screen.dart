import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/core/constants/app_dimens.dart';
import 'package:lamsa_app/features/history/domain/entities/history_item.dart';
import 'package:lamsa_app/features/history/presentation/bloc/history_bloc.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/bloc/reverse_translation_bloc.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/widgets/mic_input_card.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/widgets/recognized_text_card.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/widgets/reverse_top_bar.dart';
import 'package:lamsa_app/features/reverse_translation/presentation/widgets/sign_animation_card.dart';
import 'package:lamsa_app/features/home/presentation/cubit/home_nav_cubit.dart';

class ReverseTranslationScreen extends StatelessWidget {
  const ReverseTranslationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReverseTranslationBloc>();

    return BlocListener<ReverseTranslationBloc, ReverseTranslationState>(
      // لما يظهر نص معترف عليه جديد وانتهى الاستماع: احفظيه بالسجل
      listenWhen: (prev, curr) =>
          prev.recognizedText != curr.recognizedText &&
          curr.recognizedText.trim().isNotEmpty &&
          !curr.isListening,
      listener: (context, state) {
        context.read<HistoryBloc>().add(
              HistoryItemAdded(
                text: state.recognizedText,
                type: TranslationType.voiceToSign,
              ),
            );
      },
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.background, AppColors.backgroundDeep],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              ReverseTopBar(
                               onAccessibilityTap: () =>
                    context.read<HomeNavCubit>().select(HomeTab.settings),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    AppDimens.bottomNavReservedSpace,
                  ),
                  child: BlocBuilder<ReverseTranslationBloc,
                      ReverseTranslationState>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          MicInputCard(
                            isListening: state.isListening,
                            liveText: state.liveText,
                            onMicTap: () => bloc
                                .add(const ReverseTranslationMicToggled()),
                          ),
                          const SizedBox(height: 14),
                          SignAnimationCard(
                            phrase: state.displayPhrase,
                            speed: state.speed,
                            replayTick: state.replayTick,
                            onReplay: () => bloc.add(
                                const ReverseTranslationReplayRequested()),
                            onSpeedChanged: (speed) => bloc
                                .add(ReverseTranslationSpeedChanged(speed)),
                          ),
                          const SizedBox(height: 14),
                          RecognizedTextCard(
                            text: state.recognizedText,
                            isSpeaking: state.isSpeaking,
                            onSpeakTap: () => bloc.add(
                                const ReverseTranslationSpeakRequested()),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}