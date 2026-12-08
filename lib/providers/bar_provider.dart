import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/drink.dart';
import '../models/ingredient_match.dart';
import '../services/translation_service.dart';

class BarProvider extends ChangeNotifier {
  static const String _favoritesKey = 'favorite_drink_ids';

  final TranslationService _translationService = TranslationService();

  List<Drink> _allDrinks = <Drink>[];
  List<String> _allIngredients = <String>[];
  final Set<String> _selectedIngredients = <String>{};
  final Set<String> _favoriteIds = <String>{};
  final Map<String, String> _translatedInstructionsCache = <String, String>{};
  final Set<String> _translatingDrinkIds = <String>{};

  String _ingredientSearchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<Drink> get allDrinks => _allDrinks;
  Set<String> get selectedIngredients => _selectedIngredients;
  Set<String> get favoriteIds => _favoriteIds;
  String get ingredientSearchQuery => _ingredientSearchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String? getCachedTranslation(String drinkId) =>
      _translatedInstructionsCache[drinkId];

  bool isTranslatingDrink(String drinkId) =>
      _translatingDrinkIds.contains(drinkId);

  Future<void> translateDrinkInstructions(Drink drink) async {
    if (drink.id.isEmpty || drink.instructions.trim().isEmpty) return;
    if (_translatedInstructionsCache.containsKey(drink.id)) return;
    if (_translatingDrinkIds.contains(drink.id)) return;

    _translatingDrinkIds.add(drink.id);
    notifyListeners();

    final String? translated =
        await _translationService.translateEnToPtBr(drink.instructions);

    _translatingDrinkIds.remove(drink.id);
    if (translated != null && translated.isNotEmpty) {
      _translatedInstructionsCache[drink.id] = translated;
    }
    notifyListeners();
  }

  List<String> get filteredIngredients {
    final String query = _ingredientSearchQuery.trim().toLowerCase();
    if (query.isEmpty) return _allIngredients;
    return _allIngredients.where((String ing) => ing.contains(query)).toList();
  }

  void setDrinks(List<Drink> drinks) {
    _allDrinks = drinks;
    final Set<String> uniqueIngredients = <String>{};
    for (final Drink drink in drinks) {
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

  ({List<IngredientMatch> readyNow, List<IngredientMatch> almostReady})
      evaluateFridgeMatches({int maxMissing = 2}) {
    final List<IngredientMatch> readyNow = <IngredientMatch>[];
    final List<IngredientMatch> almostReady = <IngredientMatch>[];

    if (_selectedIngredients.isEmpty) {
      return (readyNow: readyNow, almostReady: almostReady);
    }

    for (final Drink drink in _allDrinks) {
      if (drink.ingredients.isEmpty) continue;

      final List<String> available = <String>[];
      final List<String> missing = <String>[];

      for (final String ing in drink.ingredients) {
        if (_selectedIngredients.contains(ing)) {
          available.add(ing);
        } else {
          missing.add(ing);
        }
      }

      final IngredientMatch match = IngredientMatch(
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

    almostReady.sort(
      (IngredientMatch a, IngredientMatch b) =>
          a.missingCount.compareTo(b.missingCount),
    );
    return (readyNow: readyNow, almostReady: almostReady);
  }

  Future<void> loadFavorites() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> saved = prefs.getStringList(_favoritesKey) ?? <String>[];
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

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
  }
}