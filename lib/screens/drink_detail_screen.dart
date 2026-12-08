import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/drink.dart';
import '../providers/bar_provider.dart';

class DrinkDetailScreen extends StatefulWidget {
  final Drink drink;

  const DrinkDetailScreen({super.key, required this.drink});

  @override
  State<DrinkDetailScreen> createState() => _DrinkDetailScreenState();
}

class _DrinkDetailScreenState extends State<DrinkDetailScreen> {
  bool _showOriginalEnglish = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BarProvider>().translateDrinkInstructions(widget.drink);
    });
  }

  @override
  Widget build(BuildContext context) {
    final Drink drink = widget.drink;

    return Consumer<BarProvider>(
      builder: (BuildContext context, BarProvider provider, _) {
        final bool isFav = provider.favoriteIds.contains(drink.id);
        final String? translated = provider.getCachedTranslation(drink.id);
        final bool isTranslating = provider.isTranslatingDrink(drink.id);

        final String displayedInstructions = _showOriginalEnglish
            ? drink.instructions
            : (translated ?? drink.instructions);

        return Scaffold(
          appBar: AppBar(
            title: Text(drink.name),
            actions: [
              if (translated != null)
                TextButton(
                  onPressed: () {
                    setState(() => _showOriginalEnglish = !_showOriginalEnglish);
                  },
                  child: Text(
                    _showOriginalEnglish ? 'PT-BR' : 'EN',
                    style: const TextStyle(
                      color: AppTheme.neonCyan,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              IconButton(
                onPressed: () => provider.toggleFavorite(drink.id),
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? AppTheme.neonPink : AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: drink.thumbnailUrl.isNotEmpty
                      ? Image.network(drink.thumbnailUrl, fit: BoxFit.cover)
                      : Container(
                          color: AppTheme.surfaceElevated,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.local_bar,
                            size: 48,
                            color: AppTheme.neonCyan,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _InfoPill(label: drink.category, color: AppTheme.neonCyan),
                  const SizedBox(width: 8),
                  _InfoPill(
                    label: drink.isAlcoholic ? 'Alcoólico' : 'Sem Álcool',
                    color: AppTheme.neonAmber,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'Ingredientes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ...List.generate(drink.ingredients.length, (int index) {
                final String ing = drink.ingredients[index];
                final String measure =
                    index < drink.measures.length ? drink.measures[index] : '';
                final bool hasInFridge =
                    provider.selectedIngredients.contains(ing);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: hasInFridge
                          ? AppTheme.neonCyan.withValues(alpha: 0.45)
                          : Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        hasInFridge
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 18,
                        color: hasInFridge
                            ? AppTheme.neonCyan
                            : AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          measure.isNotEmpty ? '$measure — $ing' : ing,
                          style: const TextStyle(color: AppTheme.textPrimary),
                        ),
                      ),
                      Text(
                        hasInFridge ? 'Na geladeira' : 'Falta',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: hasInFridge
                              ? AppTheme.neonCyan
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Modo de Preparo',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (isTranslating)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.neonCyan,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  displayedInstructions.isNotEmpty
                      ? displayedInstructions
                      : 'Modo de preparo não informado.',
                  style: const TextStyle(
                    height: 1.5,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final Color color;

  const _InfoPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}