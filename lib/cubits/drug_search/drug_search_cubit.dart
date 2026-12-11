// Looks up medicine names on openFDA while the user types.
// Waits until the user stops typing, and ignores answers that come back
// for an older text.

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/drug_info_repository.dart';
import 'drug_search_state.dart';

class DrugSearchCubit extends Cubit<DrugSearchState> {
  final DrugInfoRepository _repository;
  final Duration delay; // how long to wait after the last key press
  Timer? _timer;

  DrugSearchCubit(
    this._repository, {
    this.delay = const Duration(milliseconds: 400),
  }) : super(const DrugSearchState());

  void queryChanged(String text) {
    final query = text.trim();
    _timer?.cancel();
    if (query.length < 3) {
      emit(DrugSearchState(query: query));
      return;
    }
    emit(DrugSearchState(query: query, status: DrugSearchStatus.loading));
    _timer = Timer(delay, () => _search(query));
  }

  Future<void> _search(String query) async {
    try {
      final results = await _repository.search(query);
      if (isClosed || state.query != query) return;
      emit(
        DrugSearchState(
          query: query,
          status: DrugSearchStatus.done,
          suggestions: results,
        ),
      );
    } catch (_) {
      // No internet: the user can still type the name by hand.
      if (isClosed || state.query != query) return;
      emit(DrugSearchState(query: query, status: DrugSearchStatus.failed));
    }
  }

  // After picking a suggestion, hide the list.
  void clear() {
    _timer?.cancel();
    emit(const DrugSearchState());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
