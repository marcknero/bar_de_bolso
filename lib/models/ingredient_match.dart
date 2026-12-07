import 'drink.dart';

class IngredientMatch {
  final Drink drink;
  final List<String> availableIngredients;
  final List<String> missingIngredients;

  IngredientMatch({
    required this.drink,
    required this.availableIngredients,
    required this.missingIngredients,
  });

  bool get isReadyNow => missingIngredients.isEmpty;
  int get missingCount => missingIngredients.length;
}