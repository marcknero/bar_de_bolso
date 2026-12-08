import '../core/utils/ingredient_translator.dart';

class Drink {
  final String id;
  final String name;
  final String category;
  final bool isAlcoholic;
  final String instructions;
  final String thumbnailUrl;
  final List<String> ingredients;
  final List<String> measures;

  Drink({
    required this.id,
    required this.name,
    required this.category,
    required this.isAlcoholic,
    required this.instructions,
    required this.thumbnailUrl,
    required this.ingredients,
    required this.measures,
  });

  factory Drink.fromCocktailDbJson(Map<String, dynamic> json) {
    final List<String> parsedIngredients = [];
    final List<String> parsedMeasures = [];

    for (int i = 1; i <= 15; i++) {
      final rawIng = json['strIngredient$i'] as String?;
      final rawMeas = json['strMeasure$i'] as String?;

      if (rawIng != null && rawIng.trim().isNotEmpty) {
        parsedIngredients.add(IngredientTranslator.translateIngredient(rawIng));
        parsedMeasures.add((rawMeas ?? '').trim());
      }
    }

    final alcoholicField = (json['strAlcoholic'] as String? ?? '').toLowerCase();

    return Drink(
      id: json['idDrink'] as String? ?? '',
      name: json['strDrink'] as String? ?? 'Drink sem nome',
      category: IngredientTranslator.translateCategory(
        json['strCategory'] as String? ?? 'Outros',
      ),
      isAlcoholic: !alcoholicField.contains('non alcoholic'),
      instructions: json['strInstructions'] as String? ?? '',
      thumbnailUrl: json['strDrinkThumb'] as String? ?? '',
      ingredients: parsedIngredients,
      measures: parsedMeasures,
    );
  }
}