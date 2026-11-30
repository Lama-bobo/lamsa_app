import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import 'package:lamsa_app/core/constants/app_dimens.dart';
import '../bloc/settings_bloc.dart';
import '../theme/settings_colors.dart';
import 'personal_settings_page.dart';
import '../widgets/privacy_banner.dart';
import '../widgets/settings_section_title.dart';
import '../widgets/settings_slider_tile.dart';
import '../widgets/settings_switch_tile.dart';
import '../widgets/settings_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SettingsBloc>();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppPalette.background, AppPalette.backgroundDeep],
        ),
      ),
      child: SafeArea(
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            final s = state.settings;
            return ListView(
              key: const PageStorageKey('settings_list'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, AppDimens.bottomNavReservedSpace),
              children: [
                _header(),
                const SizedBox(height: 16),

                // ===== بطاقة إعداداتك الشخصية =====
                _card(
                  SettingsTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppPalette.cyan,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(s.userName.isEmpty ? 'ش' : s.userName.characters.first,
                          style: GoogleFonts.cairo(
                              fontSize: 22, fontWeight: FontWeight.w800, color: AppPalette.onAccent)),
                    ),
                    title: s.userName.isEmpty ? 'إعداداتك الشخصية' : s.userName,
                    subtitle: 'خصص لمسة حسب احتياجاتك',
                    trailing: Icon(Icons.chevron_left_rounded, color: SettingsColors.muted),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PersonalSettingsPage(),
                      ),
                    ),
                  ),
                ),

                // ===== الصوت والنطق =====
                const SettingsSectionTitle(title: 'الصوت والنطق', icon: Icons.volume_up_outlined),
                _card(
                  SettingsSliderTile(
                    icon: Icons.volume_up_rounded,
                    title: 'سرعة النطق',
                    subtitle: 'اضبط سرعة قراءة النص المترجم',
                    value: s.speechRate,
                    onChanged: (v) => bloc.add(SettingsSpeechRateChanged(v)),
                    onChangeEnd: () => bloc.add(const SettingsSpeechRateCommitted()),
                  ),
                ),

                // ===== الوصول الشامل =====
                const SettingsSectionTitle(title: 'الوصول الشامل', icon: Icons.accessibility_new_rounded),
                _card(
                  Column(
                    children: [
                      SettingsSwitchTile(
                        icon: Icons.swap_horiz_rounded,
                        iconColor: SettingsColors.orange,
                        title: 'الاستجابة اللمسية',
                        subtitle: 'تفعيل عند نجاح الترجمة',
                        value: s.hapticEnabled,
                        onChanged: (v) {
                          if (v) HapticFeedback.mediumImpact(); // تجربة فورية
                          bloc.add(SettingsHapticToggled(v));
                        },
                      ),
                      _divider(),
                      SettingsSwitchTile(
                        icon: Icons.shield_outlined,
                        iconColor: SettingsColors.purple,
                        title: 'تباين عالٍ',
                        subtitle: 'وضوح أفضل للنص والعناصر',
                        value: s.highContrast,
                        onChanged: (v) => bloc.add(SettingsHighContrastToggled(v)),
                      ),
                      _divider(),
                      SettingsSwitchTile(
                        icon: Icons.settings_outlined,
                        iconColor: AppPalette.cyan,
                        title: 'الوضع الداكن',
                        subtitle: 'مريح للعين في الإضاءة الخافتة',
                        value: s.darkMode,
                        onChanged: (v) => bloc.add(SettingsDarkModeToggled(v)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                const PrivacyBanner(),
                const SizedBox(height: 16),
                _version(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('تجربة تناسبك',
                  style: GoogleFonts.cairo(
                      fontSize: 12, fontWeight: FontWeight.w600, color: AppPalette.cyan)),
              Text('الإعدادات والوصول',
                  style: GoogleFonts.cairo(
                      fontSize: 26, fontWeight: FontWeight.w800, color: AppPalette.textPrimary)),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppPalette.cyan,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppPalette.cyan),
          ),
          child: Icon(Icons.accessibility_new_rounded, color: AppPalette.cyan, size: 22),
        ),
      ],
    );
  }

  Widget _card(Widget child) => Container(
        decoration: BoxDecoration(
          color: SettingsColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: SettingsColors.border),
        ),
        child: child,
      );

  Widget _divider() => Divider(height: 1, color: SettingsColors.border);

  Widget _version() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: SettingsColors.surfaceLight, borderRadius: BorderRadius.circular(6)),
          child: Text('ل',
              style: GoogleFonts.cairo(
                  fontSize: 11, fontWeight: FontWeight.w800, color: AppPalette.cyan)),
        ),
        const SizedBox(width: 8),
        Text('لمسة - الإصدار 2.4.0',
            style: GoogleFonts.cairo(fontSize: 11, color: SettingsColors.muted)),
      ],
    );
  }
}