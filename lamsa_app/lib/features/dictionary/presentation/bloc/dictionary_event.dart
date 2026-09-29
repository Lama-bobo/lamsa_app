part of 'dictionary_bloc.dart';

sealed class DictionaryEvent extends Equatable {
  const DictionaryEvent();

  @override
  List<Object?> get props => [];
}

final class DictionaryStarted extends DictionaryEvent {
  const DictionaryStarted();
}

final class DictionarySearchChanged extends DictionaryEvent {
  const DictionarySearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class DictionaryCategorySelected extends DictionaryEvent {
  const DictionaryCategorySelected(this.category);

  final SignCategory category;

  @override
  List<Object?> get props => [category];
}

final class DictionaryFavoriteToggled extends DictionaryEvent {
  const DictionaryFavoriteToggled(this.signId);

  final String signId;

  @override
  List<Object?> get props => [signId];
}