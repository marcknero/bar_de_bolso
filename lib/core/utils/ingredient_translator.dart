import 'dart:convert';
import 'package:flutter/services.dart';

class IngredientTranslator {
  static const String _dictionaryPath = 'assets/data/ingredients_dictionary.json';

  static Map<String, String> _ingredientsMap = <String, String>{};
  static Map<String, String> _categoriesMap = <String, String>{};
  static bool _isLoaded = false;

  static const Map<String, String> _keywordFallbacks = <String, String>{
    'watermelon': 'melancia',
    'strawberry': 'morango',
    'pineapple': 'abacaxi',
    'coconut': 'coco',
    'coffee': 'café',
    'espresso': 'café espresso',
    'lemon': 'limão siciliano',
    'lime': 'limão',
    'orange': 'laranja',
    'banana': 'banana',
    'mango': 'manga',
    'peach': 'pêssego',
    'cherry': 'cereja',
    'raspberry': 'framboesa',
    'blackberry': 'amora',
    'blueberry': 'mirtilo',
    'mint': 'hortelã',
    'ginger': 'gengibre',
    'cinnamon': 'canela',
    'vanilla': 'baunilha',
    'sugar': 'açúcar',
    'honey': 'mel',
    'milk': 'leite',
    'cream': 'creme de leite',
    'water': 'água',
    'tonic': 'água tônica',
    'soda': 'água com gás',
    'juice': 'suco',
    'rum': 'rum',
    'vodka': 'vodka',
    'gin': 'gin',
    'tequila': 'tequila',
    'whiskey': 'whiskey',
    'whisky': 'whisky',
    'wine': 'vinho',
    'beer': 'cerveja',
    'ice': 'gelo',
  };

  static Future<void> loadFromAsset() async {
    if (_isLoaded) return;

    try {
      final String rawJson = await rootBundle.loadString(_dictionaryPath);
      final Object? decoded = jsonDecode(rawJson);

      if (decoded is Map<String, dynamic>) {
        final Object? rawIngredients = decoded['ingredients'];
        if (rawIngredients is Map<String, dynamic>) {
          _ingredientsMap = rawIngredients.map(
            (String k, Object? v) => MapEntry(
              k.trim().toLowerCase(),
              (v as String? ?? k).trim().toLowerCase(),
            ),
          );
        }

        final Object? rawCategories = decoded['categories'];
        if (rawCategories is Map<String, dynamic>) {
          _categoriesMap = rawCategories.map(
            (String k, Object? v) => MapEntry(
              k.trim().toLowerCase(),
              (v as String? ?? k).trim(),
            ),
          );
        }
      }
      _isLoaded = true;
    } catch (_) {
      _isLoaded = true;
    }
  }

  static String translateIngredient(String rawEnglish) {
    final String normalized = rawEnglish.trim().toLowerCase();
    if (normalized.isEmpty) return normalized;

    // 1. Correspondência exata no dicionário JSON
    final String? exactMatch = _ingredientsMap[normalized];
    if (exactMatch != null && exactMatch.isNotEmpty) {
      return exactMatch;
    }

    // 2. Correspondência por termo-chave dentro do nome composto
    for (final MapEntry<String, String> entry in _keywordFallbacks.entries) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }

    // 3. Fallback seguro caso não exista mapeamento
    return normalized;
  }

  static String translateCategory(String rawCategory) {
    final String normalized = rawCategory.trim().toLowerCase();
    return _categoriesMap[normalized] ?? rawCategory;
  }
}