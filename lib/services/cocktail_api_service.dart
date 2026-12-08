import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/drink.dart';

class CocktailApiService {
  static const String _baseUrl = 'https://www.thecocktaildb.com/api/json/v1/1';
  static const String _fallbackAssetPath = 'assets/data/cocktails_fallback.json';

  final http.Client _client;

  CocktailApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Drink>> fetchCatalog({
    List<String> searchTerms = const [
      'margarita',
      'mojito',
      'gin',
      'rum',
      'vodka',
      'coffee',
      'espresso',
      'caipirinha',
      'whiskey',
      'tequila',
    ],
  }) async {
    final Map<String, Drink> uniqueDrinksById = <String, Drink>{};

    try {
      for (final String term in searchTerms) {
        final Uri uri = Uri.parse(
          '$_baseUrl/search.php?s=${Uri.encodeQueryComponent(term)}',
        );

        final http.Response response = await _client
            .get(uri)
            .timeout(const Duration(seconds: 8));

        if (response.statusCode == 200) {
          final Object? rawDecoded = jsonDecode(response.body);
          if (rawDecoded is Map<String, dynamic>) {
            final Object? rawDrinks = rawDecoded['drinks'];
            if (rawDrinks is List<dynamic>) {
              for (final Object? item in rawDrinks) {
                if (item is Map<String, dynamic>) {
                  final Drink drink = Drink.fromCocktailDbJson(item);
                  if (drink.id.isNotEmpty) {
                    uniqueDrinksById[drink.id] = drink;
                  }
                }
              }
            }
          }
        }
      }

      // Garante também receitas que levam "Coffee" como ingrediente, mesmo sem "coffee" no nome.
      await _fetchByIngredientAndMerge('Coffee', uniqueDrinksById);

      if (uniqueDrinksById.isNotEmpty) {
        return uniqueDrinksById.values.toList();
      }
    } on TimeoutException {
      // Fallback para o JSON local em caso de lentidão/timeout na rede.
    } catch (_) {
      // Fallback para qualquer falha de conexão ou parse da API.
    }

    return _loadFallbackDrinks();
  }

  Future<void> _fetchByIngredientAndMerge(
    String ingredientName,
    Map<String, Drink> targetMap,
  ) async {
    try {
      final Uri filterUri = Uri.parse(
        '$_baseUrl/filter.php?i=${Uri.encodeQueryComponent(ingredientName)}',
      );
      final http.Response filterResp = await _client
          .get(filterUri)
          .timeout(const Duration(seconds: 8));

      if (filterResp.statusCode != 200) return;
      final Object? decoded = jsonDecode(filterResp.body);
      if (decoded is! Map<String, dynamic>) return;
      final Object? list = decoded['drinks'];
      if (list is! List<dynamic>) return;

      for (final Object? entry in list.take(8)) {
        if (entry is Map<String, dynamic>) {
          final String? id = entry['idDrink'] as String?;
          if (id != null && id.isNotEmpty && !targetMap.containsKey(id)) {
            final Uri lookupUri = Uri.parse('$_baseUrl/lookup.php?i=$id');
            final http.Response detailResp = await _client
                .get(lookupUri)
                .timeout(const Duration(seconds: 8));

            if (detailResp.statusCode == 200) {
              final Object? detailDecoded = jsonDecode(detailResp.body);
              if (detailDecoded is Map<String, dynamic>) {
                final Object? drinksList = detailDecoded['drinks'];
                if (drinksList is List<dynamic> && drinksList.isNotEmpty) {
                  final Object? first = drinksList.first;
                  if (first is Map<String, dynamic>) {
                    final Drink drink = Drink.fromCocktailDbJson(first);
                    if (drink.id.isNotEmpty) {
                      targetMap[drink.id] = drink;
                    }
                  }
                }
              }
            }
          }
        }
      }
    } catch (_) {
      // Ignora falha pontual nesse filtro auxiliar sem quebrar o catálogo principal.
    }
  }

  Future<List<Drink>> _loadFallbackDrinks() async {
    try {
      final String rawJson = await rootBundle.loadString(_fallbackAssetPath);
      final Object? rawDecoded = jsonDecode(rawJson);

      if (rawDecoded is! Map<String, dynamic>) {
        return <Drink>[];
      }

      final Object? rawDrinks = rawDecoded['drinks'];
      if (rawDrinks is! List<dynamic>) {
        return <Drink>[];
      }

      final List<Drink> drinks = <Drink>[];
      for (final Object? item in rawDrinks) {
        if (item is Map<String, dynamic>) {
          final Drink drink = Drink.fromCocktailDbJson(item);
          if (drink.id.isNotEmpty) {
            drinks.add(drink);
          }
        }
      }

      return drinks;
    } catch (_) {
      return <Drink>[];
    }
  }
}