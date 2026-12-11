// openFDA suggestions: parsing the answer and the search Cubit.

import 'package:dawini/cubits/drug_search/drug_search_cubit.dart';
import 'package:dawini/cubits/drug_search/drug_search_state.dart';
import 'package:dawini/repositories/drug_info_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeDrugs implements DrugInfoRepository {
  bool fail = false;
  final queries = <String>[];

  @override
  Future<List<DrugSuggestion>> search(String query) async {
    queries.add(query);
    if (fail) throw Exception('offline');
    return [DrugSuggestion(name: '${query}ine', strength: '500 mg')];
  }
}

void main() {
  test('parseResults removes duplicates and cleans names', () {
    final list = OpenFdaDrugInfoRepository.parseResults([
      {
        'brand_name': 'METFORMIN HYDROCHLORIDE',
        'generic_name': 'METFORMIN HYDROCHLORIDE',
        'active_ingredients': [
          {'name': 'METFORMIN', 'strength': '500 mg/1'},
        ],
      },
      {
        'brand_name': 'Metformin Hydrochloride',
        'active_ingredients': [
          {'name': 'METFORMIN', 'strength': '500 mg/1'},
        ],
      },
      {
        'brand_name': 'Metformin Hydrochloride',
        'active_ingredients': [
          {'name': 'METFORMIN', 'strength': '850 mg/1'},
        ],
      },
      {'generic_name': 'no brand, skipped'},
    ]);
    expect(list.map((s) => '${s.name} ${s.strength}'), [
      'Metformin Hydrochloride 500 mg',
      'Metformin Hydrochloride 850 mg',
    ]);
  });

  test('a 404 from openFDA means no match, not an error', () async {
    final repo = OpenFdaDrugInfoRepository(
      MockClient((_) async => http.Response('{}', 404)),
    );
    expect(await repo.search('zzqx'), isEmpty);
  });

  test('short text does not call the API', () async {
    final repo = OpenFdaDrugInfoRepository(
      MockClient((_) async => fail('should not be called')),
    );
    expect(await repo.search('ab'), isEmpty);
  });

  test('cubit waits for typing to stop and keeps the last answer', () async {
    final fake = _FakeDrugs();
    final cubit = DrugSearchCubit(fake, delay: Duration.zero);

    cubit.queryChanged('par');
    cubit.queryChanged('para');
    expect(cubit.state.status, DrugSearchStatus.loading);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(fake.queries, ['para']);
    expect(cubit.state.status, DrugSearchStatus.done);
    expect(cubit.state.suggestions.single.name, 'paraine');

    cubit.clear();
    expect(cubit.state, const DrugSearchState());
    await cubit.close();
  });

  test('cubit shows the offline hint when the request fails', () async {
    final fake = _FakeDrugs()..fail = true;
    final cubit = DrugSearchCubit(fake, delay: Duration.zero);
    cubit.queryChanged('ibuprofen');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(cubit.state.status, DrugSearchStatus.failed);
    await cubit.close();
  });
}
