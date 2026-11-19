import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamsa_app/core/constants/app_dimens.dart';

import 'package:lamsa_app/core/speech/usecases/speech_usecases.dart';
import '../bloc/history_bloc.dart';
import '../theme/history_colors.dart';
import '../widgets/emergency_card.dart';
import '../widgets/history_filter_bar.dart';
import '../widgets/history_header.dart';
import '../widgets/history_segmented_tabs.dart';
import '../widgets/history_tile.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  /// ينطق النص بالسرعة المحفوظة في الإعدادات
  void _speak(String text) => context.read<SpeakText>()(text);
    Future<void> _confirmClear(HistoryBloc bloc) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('مسح السجل'),
          content: const Text(
            'سيتم حذف عناصر السجل غير المحفوظة. العبارات المحفوظة (⭐) تبقى كما هي.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                bloc.add(HistoryCleared());
                Navigator.of(dialogContext).pop();
              },
              child: const Text(
                'مسح',
                style: TextStyle(color: Color(0xFFEF4444)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HistoryBloc>();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: HistoryColors.bg,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0B2A3A), HistoryColors.bg],
              begin: Alignment.topCenter,
              end: Alignment.center,
            ),
          ),
          child: SafeArea(
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) {
                final items = state.visible;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                      16, 16, 16, AppDimens.bottomNavReservedSpace),
                  children: [
                    const HistoryHeader(),
                    const SizedBox(height: 16),
                    HistorySegmentedTabs(
                      selected: state.tab,
                      savedCount: state.favoritesCount,
                      onChanged: (t) => bloc.add(HistoryTabChanged(t)),
                    ),
                    const SizedBox(height: 20),
                    _emergencySection(),
                    const SizedBox(height: 18),
                    HistoryFilterBar(
                      selected: state.filter,
                      onChanged: (f) => bloc.add(HistoryFilterChanged(f)),
                     onClear: () => _confirmClear(bloc),
                    ),
                    const SizedBox(height: 14),
                    Row(children: [
                      Text(
                          state.tab == HistoryTab.recent
                              ? 'السجل الأخير'
                              : 'العبارات المحفوظة',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Text('${items.length} عبارات',
                          style: const TextStyle(
                              fontSize: 11, color: HistoryColors.textMuted)),
                    ]),
                    const SizedBox(height: 10),
                    _list(state, items, bloc),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _emergencySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('وصول سريع',
                  style: TextStyle(fontSize: 11, color: HistoryColors.textMuted)),
              Text('عبارات الطوارئ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ]),
          ),
          Row(children: [
            Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                    color: HistoryColors.cyan, shape: BoxShape.circle)),
            const SizedBox(width: 5),
            const Text('جاهز للنطق',
                style: TextStyle(fontSize: 11, color: HistoryColors.cyan)),
          ]),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: EmergencyCard(
              icon: Icons.favorite_border_rounded,
              text: 'أحتاج مساعدة طبية',
              startColor: HistoryColors.medicalStart,
              endColor: HistoryColors.medicalEnd,
              accent: HistoryColors.danger,
              onSpeak: () => _speak('أحتاج مساعدة طبية'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: EmergencyCard(
              icon: Icons.local_hospital_outlined,
              text: 'أين أقرب مستشفى؟',
              startColor: HistoryColors.hospitalStart,
              endColor: HistoryColors.hospitalEnd,
              accent: HistoryColors.cyan,
              onSpeak: () => _speak('أين أقرب مستشفى؟'),
            ),
          ),
        ]),
      ],
    );
  }

  Widget _list(HistoryState state, List items, HistoryBloc bloc) {
    if (state.loading) {
      return const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()));
    }
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
            child: Text('لا توجد عبارات بعد',
                style: TextStyle(color: HistoryColors.textMuted))),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: HistoryColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HistoryColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: HistoryColors.border),
            HistoryTile(
              key: ValueKey(items[i].id),
              item: items[i],
              onToggleFavorite: () =>
                  bloc.add(HistoryFavoriteToggled(items[i].id)),
            ),
          ],
        ],
      ),
    );
  }
}