import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lamsa_app/features/dictionary/domain/entities/sign.dart';
import 'package:lamsa_app/features/dictionary/domain/entities/sign_category.dart';
import 'package:lamsa_app/features/dictionary/domain/repositories/sign_dictionary_repository.dart';
import 'package:lamsa_app/features/dictionary/domain/repositories/sign_favorites_repository.dart';

part 'dictionary_event.dart';
part 'dictionary_state.dart';

class DictionaryBloc extends Bloc<DictionaryEvent, DictionaryState> {
  DictionaryBloc({
    required SignDictionaryRepository repository,
    required SignFavoritesRepository favorites,
  })  : _repository = repository,
        _favorites = favorites,
        super(const DictionaryState()) {
    on<DictionaryStarted>(_onStarted);
    on<DictionarySearchChanged>(_onSearchChanged);
    on<DictionaryCategorySelected>(_onCategorySelected);
    on<DictionaryFavoriteToggled>(_onFavoriteToggled);
  }

  final SignDictionaryRepository _repository;
  final SignFavoritesRepository _favorites;

  Future<void> _onStarted(
    DictionaryStarted event,
    Emitter<DictionaryState> emit,
  ) async {
    final signs = await _repository.fetchSigns();
    emit(
      state.copyWith(
        status: DictionaryStatus.loaded,
        favoriteIds: _favorites.load(),
        allSigns: signs,
        filteredSigns: _filter(
          signs,
          category: state.selectedCategory,
          query: state.query,
        ),
      ),
    );
  }

  void _onSearchChanged(
    DictionarySearchChanged event,
    Emitter<DictionaryState> emit,
  ) {
    emit(
      state.copyWith(
        query: event.query,
        filteredSigns: _filter(
          state.allSigns,
          category: state.selectedCategory,
          query: event.query,
        ),
      ),
    );
  }

  void _onCategorySelected(
    DictionaryCategorySelected event,
    Emitter<DictionaryState> emit,
  ) {
    emit(
      state.copyWith(
        selectedCategory: event.category,
        filteredSigns: _filter(
          state.allSigns,
          category: event.category,
          query: state.query,
        ),
      ),
    );
  }

  Future<void> _onFavoriteToggled(
    DictionaryFavoriteToggled event,
    Emitter<DictionaryState> emit,
  ) async {
    final updated = Set<String>.from(state.favoriteIds);
    if (!updated.add(event.signId)) {
      updated.remove(event.signId);
    }
    emit(state.copyWith(favoriteIds: updated));
    await _favorites.save(updated);
  }

  List<Sign> _filter(
    List<Sign> source, {
    required SignCategory category,
    required String query,
  }) {
    final trimmedQuery = query.trim();
    return source.where((sign) {
      final matchesCategory =
          category == SignCategory.all || sign.category == category;
      final matchesQuery = trimmedQuery.isEmpty ||
          sign.title.contains(trimmedQuery) ||
          sign.subtitle.contains(trimmedQuery);
      return matchesCategory && matchesQuery;
    }).toList(growable: false);
  }
}