import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_colors.dart';
import 'package:lamsa_app/core/speech/presentation/voice_input_cubit.dart';
import 'package:lamsa_app/features/history/domain/entities/history_item.dart';
import 'package:lamsa_app/features/history/presentation/bloc/history_bloc.dart';

/// زر الميكروفون: بيسمع، بيعرض النص، وبيحفظه بالسجل لما تخلص الجملة.
class VoiceMicButton extends StatelessWidget {
  /// اختياري: بيتنادى لما تكتمل الجملة (هون بتربطي ترجمة النص لإشارات)
  final ValueChanged<String>? onFinalText;

  const VoiceMicButton({super.key, this.onFinalText});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VoiceInputCubit, VoiceInputState>(
      // بس لما الجملة تكتمل
      listenWhen: (prev, curr) =>
          !prev.isFinal && curr.isFinal && curr.text.isNotEmpty,
      listener: (context, state) {
        // 1) حفظ بالسجل
        context.read<HistoryBloc>().add(
              HistoryItemAdded(
                text: state.text,
                type: TranslationType.voiceToSign,
              ),
            );
        // 2) إخبار الشاشة (لترجمة النص لإشارات)
        onFinalText?.call(state.text);
      },
      builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // النص اللي انسمع
            Text(
              state.text.isEmpty ? 'اضغطي على الميكروفون وتحدّثي' : state.text,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 16,
                color: state.text.isEmpty
                    ? AppColors.textSecondary
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // الزر
            GestureDetector(
              onTap: () => context.read<VoiceInputCubit>().toggle(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: state.isListening
                      ? Colors.redAccent
                      : AppColors.cyan,
                  boxShadow: [
                    BoxShadow(
                      color: (state.isListening
                              ? Colors.redAccent
                              : AppColors.cyan),
                         
                      blurRadius: state.isListening ? 24 : 12,
                    ),
                  ],
                ),
                child: Icon(
                  state.isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 34,
                  color: AppColors.backgroundDeep,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // حالة الزر / الأخطاء
            Text(
              _statusText(state),
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
      },
    );
  }

  String _statusText(VoiceInputState s) {
    switch (s.status) {
      case VoiceStatus.listening:
        return 'جاري الاستماع...';
      case VoiceStatus.permissionDenied:
        return 'فعّلي إذن الميكروفون من إعدادات الجهاز';
      case VoiceStatus.unavailable:
        return 'التعرّف على الكلام غير متوفر على هذا الجهاز';
      case VoiceStatus.error:
        return 'صار خطأ، جرّبي مرة ثانية';
      case VoiceStatus.idle:
        return 'اضغطي للبدء';
    }
  }
}