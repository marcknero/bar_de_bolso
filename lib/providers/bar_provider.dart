import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/drink.dart';
import '../models/ingredient_match.dart';

class BarProvider extends ChangeNotifier {
  static const _favoritesKey = 'favorite_drink_ids';

  List<Drink> _allDrinks = [];
  List<String> _allIngredients = [];
  final Set<String> _selectedIngredients = {};
  final Set<String> _favoriteIds = {};

  String _ingredientSearchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<Drink> get allDrinks => _allDrinks;
  Set<String> get selectedIngredients => _selectedIngredients;
  Set<String> get favoriteIds => _favoriteIds;
  String get ingredientSearchQuery => _ingredientSearchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Lista de ingredientes filtrada pela digitação do usuário
  List<String> get filteredIngredients {
    final query = _ingredientSearchQuery.trim().toLowerCase();
    if (query.isEmpty) return _allIngredients;
    return _allIngredients.where((ing) => ing.contains(query)).toList();
  }

  void setDrinks(List<Drink> drinks) {
    _allDrinks = drinks;
    final Set<String> uniqueIngredients = {};
    for (final drink in drinks) {
      uniqueIngredients.addAll(drink.ingredients);
    }
    _allIngredients = uniqueIngredients.toList()..sort();
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void updateIngredientSearchQuery(String query) {
    _ingredientSearchQuery = query;
    notifyListeners();
  }

  void toggleIngredient(String ingredient) {
    if (_selectedIngredients.contains(ingredient)) {
      _selectedIngredients.remove(ingredient);
    } else {
      _selectedIngredients.add(ingredient);
    }
    notifyListeners();
  }

  void clearSelectedIngredients() {
    _selectedIngredients.clear();
    notifyListeners();
  }

  /// Calcula receitas prontas (0 faltando) e quase prontas (1 ou 2 faltando)
  ({List<IngredientMatch> readyNow, List<IngredientMatch> almostReady})
      evaluateFridgeMatches({int maxMissing = 2}) {
    final List<IngredientMatch> readyNow = [];
    final List<IngredientMatch> almostReady = [];

    if (_selectedIngredients.isEmpty) {
      return (readyNow: readyNow, almostReady: almostReady);
    }

    for (final drink in _allDrinks) {
      if (drink.ingredients.isEmpty) continue;

      final available = <String>[];
      final missing = <String>[];

      for (final ing in drink.ingredients) {
        if (_selectedIngredients.contains(ing)) {
          available.add(ing);
        } else {
          missing.add(ing);
        }
      }

      final match = IngredientMatch(
        drink: drink,
        availableIngredients: available,
        missingIngredients: missing,
      );

      if (match.isReadyNow) {
        readyNow.add(match);
      } else if (match.missingCount <= maxMissing) {
        almostReady.add(match);
      }
    }

    almostReady.sort((a, b) => a.missingCount.compareTo(b.missingCount));
    return (readyNow: readyNow, almostReady: almostReady);
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_favoritesKey) ?? [];
    _favoriteIds
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  Future<void> toggleFavorite(String drinkId) async {
    if (_favoriteIds.contains(drinkId)) {
      _favoriteIds.remove(drinkId);
    } else {
      _favoriteIds.add(drinkId);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
  }
}