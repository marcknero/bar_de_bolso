import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/drink.dart';
import '../providers/bar_provider.dart';
import '../widgets/drink_card.dart';
import 'drink_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Todos';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BarProvider>(
      builder: (context, provider, _) {
        final categories = <String>{
          'Todos',
          ...provider.allDrinks.map((d) => d.category),
        }.toList();

        final query = _searchController.text.trim().toLowerCase();
        final filteredDrinks = provider.allDrinks.where((drink) {
          final matchesCategory =
              _selectedCategory == 'Todos' || drink.category == _selectedCategory;
          final matchesQuery = query.isEmpty ||
              drink.name.toLowerCase().contains(query) ||
              drink.ingredients.any((ing) => ing.contains(query));
          return matchesCategory && matchesQuery;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.local_bar, color: AppTheme.neonCyan),
                SizedBox(width: 10),
                Text('Bar de Bolso'),
              ],
            ),
          ),
          body: _buildBody(context, provider, categories, filteredDrinks),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    BarProvider provider,
    List<String> categories,
    List<Drink> drinks,
  ) {
    if (provider.isLoading && provider.allDrinks.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.neonCyan),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Buscar drink por nome ou ingrediente...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = category == _selectedCategory;
              return ChoiceChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (_) => setState(() => _selectedCategory = category),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: drinks.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhum drink encontrado com esse filtro.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: drinks.length,
                  itemBuilder: (context, index) {
                    final drink = drinks[index];
                    return DrinkCard(
                      drink: drink,
                      isFavorite: provider.favoriteIds.contains(drink.id),
                      onTap: () => _openDetail(context, drink),
                      onFavoriteToggle: () => provider.toggleFavorite(drink.id),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _openDetail(BuildContext context, Drink drink) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DrinkDetailScreen(drink: drink)),
    );
  }
}