import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/bar_provider.dart';
import '../widgets/drink_card.dart';
import 'drink_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BarProvider>(
      builder: (context, provider, _) {
        final favoriteDrinks = provider.allDrinks
            .where((drink) => provider.favoriteIds.contains(drink.id))
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Minha Adega (Favoritos)'),
          ),
          body: favoriteDrinks.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Você ainda não salvou drinks favoritos. Toque no coração em qualquer receita para guardar aqui.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: favoriteDrinks.length,
                  itemBuilder: (context, index) {
                    final drink = favoriteDrinks[index];
                    return DrinkCard(
                      drink: drink,
                      isFavorite: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DrinkDetailScreen(drink: drink),
                          ),
                        );
                      },
                      onFavoriteToggle: () => provider.toggleFavorite(drink.id),
                    );
                  },
                ),
        );
      },
    );
  }
}