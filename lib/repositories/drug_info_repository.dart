// Medicine name suggestions from openFDA (free public API of the US Food and
// Drug Administration, no key needed). Only the typed name is sent, nothing
// about the user.

import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;

class DrugSuggestion extends Equatable {
  final String name;
  final String genericName;
  final String strength; // e.g. "500 mg", can be empty

  const DrugSuggestion({
    required this.name,
    this.genericName = '',
    this.strength = '',
  });

  @override
  List<Object?> get props => [name, genericName, strength];
}

abstract class DrugInfoRepository {
  Future<List<DrugSuggestion>> search(String query);
}

class OpenFdaDrugInfoRepository implements DrugInfoRepository {
  final http.Client _client;

  OpenFdaDrugInfoRepository([http.Client? client])
    : _client = client ?? http.Client();

  static const _maxSuggestions = 6;

  @override
  Future<List<DrugSuggestion>> search(String query) async {
    // openFDA search syntax breaks on symbols, keep letters and digits only.
    // The "*" at the end means "starts with".
    final word = query
        .trim()
        .split(RegExp(r'\s+'))
        .first
        .replaceAll(RegExp(r'[^A-Za-z0-9-]'), '');
    if (word.length < 3) return [];

    final uri = Uri.parse(
      'https://api.fda.gov/drug/ndc.json'
      '?search=brand_name:$word*+generic_name:$word*&limit=50',
    );
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));
    // openFDA answers 404 when nothing matches.
    if (response.statusCode == 404) return [];
    if (response.statusCode != 200) {
      throw Exception('openFDA error ${response.statusCode}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return parseResults(json['results'] as List? ?? const []);
  }

  // The same medicine comes back once per package, keep one of each
  // name + strength.
  static List<DrugSuggestion> parseResults(List results) {
    final seen = <String>{};
    final list = <DrugSuggestion>[];
    for (final r in results.cast<Map<String, dynamic>>()) {
      final name = _titleCase(r['brand_name'] as String? ?? '');
      if (name.isEmpty) continue;
      final ingredients = r['active_ingredients'] as List? ?? const [];
      final strength = ingredients.length == 1
          ? _cleanStrength(
              (ingredients.first as Map)['strength'] as String? ?? '',
            )
          : '';
      if (!seen.add('${name.toLowerCase()}|$strength')) continue;
      list.add(
        DrugSuggestion(
          name: name,
          genericName: _titleCase(r['generic_name'] as String? ?? ''),
          strength: strength,
        ),
      );
      if (list.length == _maxSuggestions) break;
    }
    return list;
  }

  // "500 mg/1" means 500 mg per tablet, the "/1" is noise for the user.
  static String _cleanStrength(String s) =>
      s.replaceAll(RegExp(r'/1$'), '').trim();

  // openFDA often writes names in capitals: "METFORMIN" -> "Metformin".
  static String _titleCase(String s) => s
      .trim()
      .toLowerCase()
      .split(' ')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
