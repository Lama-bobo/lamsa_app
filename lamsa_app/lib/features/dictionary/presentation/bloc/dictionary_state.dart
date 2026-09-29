part of 'dictionary_bloc.dart';

enum DictionaryStatus { loading, loaded }

class DictionaryState extends Equatable {
  const DictionaryState({
    this.status = DictionaryStatus.loading,
    this.allSigns = const <Sign>[],
    this.filteredSigns = const <Sign>[],
    this.query = '',
    this.selectedCategory = SignCategory.dailyLife,
    this.favoriteIds = const <String>{},
  });

  final DictionaryStatus status;
  final List<Sign> allSigns;
  final List<Sign> filteredSigns;
  final String query;
  final SignCategory selectedCategory;
  final Set<String> favoriteIds;

  DictionaryState copyWith({
    DictionaryStatus? status,
    List<Sign>? allSigns,
    List<Sign>? filteredSigns,
    String? query,
    SignCategory? selectedCategory,
    Set<String>? favoriteIds,
  }) {
    return DictionaryState(
      status: status ?? this.status,
      allSigns: allSigns ?? this.allSigns,
      filteredSigns: filteredSigns ?? this.filteredSigns,
      query: query ?? this.query,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      favoriteIds: favoriteIds ?? this.favoriteIds,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allSigns,
        filteredSigns,
        query,
        selectedCategory,
        favoriteIds,
      ];
}