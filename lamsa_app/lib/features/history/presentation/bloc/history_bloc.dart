import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/history_item.dart';
import '../../domain/usecases/history_usecases.dart';

enum HistoryTab { recent, saved }
enum HistoryFilter { latest, mostUsed }

// ---- Events ----
abstract class HistoryEvent extends Equatable {
  const HistoryEvent();
  @override
  List<Object?> get props => [];
}

class HistoryStarted extends HistoryEvent {}

class HistoryTabChanged extends HistoryEvent {
  final HistoryTab tab;
  const HistoryTabChanged(this.tab);
  @override
  List<Object?> get props => [tab];
}

class HistoryFilterChanged extends HistoryEvent {
  final HistoryFilter filter;
  const HistoryFilterChanged(this.filter);
  @override
  List<Object?> get props => [filter];
}

/// إضافة ترجمة جديدة للسجل
class HistoryItemAdded extends HistoryEvent {
  final String text;
  final TranslationType type;
  const HistoryItemAdded({required this.text, required this.type});
  @override
  List<Object?> get props => [text, type];
}

class HistoryFavoriteToggled extends HistoryEvent {
  final String id;
  const HistoryFavoriteToggled(this.id);
  @override
  List<Object?> get props => [id];
}

class HistoryCleared extends HistoryEvent {}

// ---- State ----
class HistoryState extends Equatable {
  final List<HistoryItem> items;
  final HistoryTab tab;
  final HistoryFilter filter;
  final bool loading;

  const HistoryState({
    this.items = const [],
    this.tab = HistoryTab.recent,
    this.filter = HistoryFilter.latest,
    this.loading = true,
  });

  int get favoritesCount => items.where((e) => e.isFavorite).length;

  List<HistoryItem> get visible {
    final list = (tab == HistoryTab.saved ? items.where((e) => e.isFavorite) : items).toList();
    if (filter == HistoryFilter.latest) {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else {
      list.sort((a, b) => b.usageCount.compareTo(a.usageCount));
    }
    return list;
  }

  HistoryState copyWith({List<HistoryItem>? items, HistoryTab? tab, HistoryFilter? filter, bool? loading}) =>
      HistoryState(
        items: items ?? this.items,
        tab: tab ?? this.tab,
        filter: filter ?? this.filter,
        loading: loading ?? this.loading,
      );

  @override
  List<Object?> get props => [items, tab, filter, loading];
}

// ---- Bloc ----
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final GetHistory getHistory;
  final AddHistoryItem addHistoryItem;
  final ToggleFavorite toggleFavorite;
  final ClearHistory clearHistory;

  HistoryBloc({
    required this.getHistory,
    required this.addHistoryItem,
    required this.toggleFavorite,
    required this.clearHistory,
  }) : super(const HistoryState()) {
    on<HistoryStarted>((e, emit) async =>
        emit(state.copyWith(items: await getHistory(), loading: false)));
    on<HistoryTabChanged>((e, emit) => emit(state.copyWith(tab: e.tab)));
    on<HistoryFilterChanged>((e, emit) => emit(state.copyWith(filter: e.filter)));
    on<HistoryItemAdded>((e, emit) async {
      await addHistoryItem(e.text, e.type);
      emit(state.copyWith(items: await getHistory()));
    });
    on<HistoryFavoriteToggled>((e, emit) async {
      await toggleFavorite(e.id);
      emit(state.copyWith(items: await getHistory()));
    });
    on<HistoryCleared>((e, emit) async {
      await clearHistory();
      emit(state.copyWith(items: await getHistory()));
    });
  }
}