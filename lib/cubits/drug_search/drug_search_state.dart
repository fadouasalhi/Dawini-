// What the "Add medicine" name field shows under it while the user types.

import 'package:equatable/equatable.dart';

import '../../repositories/drug_info_repository.dart';

enum DrugSearchStatus { idle, loading, done, failed }

class DrugSearchState extends Equatable {
  final String query;
  final DrugSearchStatus status;
  final List<DrugSuggestion> suggestions;

  const DrugSearchState({
    this.query = '',
    this.status = DrugSearchStatus.idle,
    this.suggestions = const [],
  });

  @override
  List<Object?> get props => [query, status, suggestions];
}
