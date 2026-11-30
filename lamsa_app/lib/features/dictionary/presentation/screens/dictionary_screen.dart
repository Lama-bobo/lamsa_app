import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lamsa_app/core/constants/app_palette.dart';
import 'package:lamsa_app/core/constants/app_dimens.dart';
import 'package:lamsa_app/features/dictionary/presentation/bloc/dictionary_bloc.dart';
import 'package:lamsa_app/features/dictionary/presentation/widgets/category_chip_bar.dart';
import 'package:lamsa_app/features/dictionary/presentation/widgets/dictionary_header.dart';
import 'package:lamsa_app/features/dictionary/presentation/widgets/dictionary_search_bar.dart';
import 'package:lamsa_app/features/dictionary/presentation/widgets/sign_card.dart';
import 'package:lamsa_app/features/dictionary/presentation/widgets/sign_detail_sheet.dart';

class DictionaryScreen extends StatelessWidget {
  const DictionaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DictionaryBloc>();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppPalette.background, AppPalette.backgroundDeep],
        ),
      ),
      child: SafeArea(
        child: BlocBuilder<DictionaryBloc, DictionaryState>(
          builder: (context, state) {
            if (state.status == DictionaryStatus.loading) {
              return Center(
                child: CircularProgressIndicator(color: AppPalette.cyan),
              );
            }

            return Column(
              children: [
                const DictionaryHeader(signCount: 500),
                DictionarySearchBar(
                  onChanged: (value) =>
                      bloc.add(DictionarySearchChanged(value)),
                ),
                const SizedBox(height: 14),
                CategoryChipBar(
                  selected: state.selectedCategory,
                  onSelected: (category) =>
                      bloc.add(DictionaryCategorySelected(category)),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Text(
                        '${state.filteredSigns.length} نتائج',
                        style: GoogleFonts.cairo(
                          fontSize: 12,
                          color: AppPalette.textSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'الإشارات الشائعة',
                        style: GoogleFonts.cairo(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppPalette.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: state.filteredSigns.isEmpty
                      ? Center(
                          child: Text(
                            'لا توجد نتائج مطابقة',
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              color: AppPalette.textSecondary,
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            AppDimens.bottomNavReservedSpace,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: state.filteredSigns.length,
                          itemBuilder: (context, index) {
                            final sign = state.filteredSigns[index];
                            return SignCard(
                              sign: sign,
                              isFavorite: state.favoriteIds.contains(sign.id),
                              onTap: () => SignDetailSheet.show(context, sign),
                              onFavoriteToggle: () => bloc
                                  .add(DictionaryFavoriteToggled(sign.id)),
                              onPlayPreview: () => SignDetailSheet.show(
                                context,
                                sign,
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}