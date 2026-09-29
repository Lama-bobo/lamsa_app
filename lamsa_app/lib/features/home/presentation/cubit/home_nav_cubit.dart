import 'package:flutter_bloc/flutter_bloc.dart';

enum HomeTab { live, voice, dictionary, history, settings }

class HomeNavCubit extends Cubit<HomeTab> {
  HomeNavCubit() : super(HomeTab.live);

  void select(HomeTab tab) {
    if (tab != state) emit(tab);
  }
}