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