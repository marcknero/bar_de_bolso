import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../models/drink.dart';
import '../models/ingredient_match.dart';
import '../providers/bar_provider.dart';
import '../widgets/drink_card.dart';
import 'drink_detail_screen.dart';

class FridgeScreen extends StatefulWidget {
  const FridgeScreen({super.key});

  @override
  State<FridgeScreen> createState() => _FridgeScreenState();
}

class _FridgeScreenState extends State<FridgeScreen> {
  final TextEditingController _ingredientController = TextEditingController();
  final FocusNode _ingredientFocusNode = FocusNode();

  @override
  void dispose() {
    _ingredientController.dispose();
    _ingredientFocusNode.dispose();
    super.dispose();
  }

  void _clearSearchField(BarProvider provider) {
    if (_ingredientController.text.isNotEmpty) {
      _ingredientController.clear();
    }
    if (provider.ingredientSearchQuery.isNotEmpty) {
      provider.updateIngredientSearchQuery('');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BarProvider>(
      builder: (BuildContext context, BarProvider provider, _) {
        final List<String> selected = provider.selectedIngredients.toList()..sort();
        final List<String> availableOptions = provider.filteredIngredients;
        final ({
          List<IngredientMatch> almostReady,
          List<IngredientMatch> readyNow,
        }) matches = provider.evaluateFridgeMatches(maxMissing: 2);

        return Scaffold(
          appBar: AppBar(
            title: const Text('O que tem na Geladeira?'),
            actions: [
              if (selected.isNotEmpty)
                TextButton(
                  onPressed: () {
                    provider.clearSelectedIngredients();
                    _clearSearchField(provider);
                    _ingredientFocusNode.requestFocus();
                  },
                  child: const Text(
                    'Limpar',
                    style: TextStyle(color: AppTheme.neonAmber),
                  ),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              TextField(
                controller: _ingredientController,
                focusNode: _ingredientFocusNode,
                onChanged: provider.updateIngredientSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Digite para filtrar ingredientes (ex: rum, limão, café)...',
                  prefixIcon: const Icon(Icons.filter_list),
                  suffixIcon: _ingredientController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _clearSearchField(provider);
                            _ingredientFocusNode.requestFocus();
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              if (selected.isNotEmpty) ...[
                const Text(
                  'Selecionados na geladeira:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.neonCyan,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: selected.map((String ing) {
                    return InputChip(
                      label: Text(ing),
                      selected: true,
                      onDeleted: () => provider.toggleIngredient(ing),
                      deleteIconColor: AppTheme.neonCyan,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
              ],
              const Text(
                'Toque para adicionar ou remover:',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 132,
                child: availableOptions.isEmpty
                    ? const Center(
                        child: Text(
                          'Nenhum ingrediente corresponde à sua digitação.',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: availableOptions.map((String ing) {
                            final bool isSelected =
                                provider.selectedIngredients.contains(ing);
                            return FilterChip(
                              label: Text(ing),
                              selected: isSelected,
                              onSelected: (bool nowSelected) {
                                provider.toggleIngredient(ing);
                                if (nowSelected) {
                                  _clearSearchField(provider);
                                  _ingredientFocusNode.requestFocus();
                                }
                              },
                            );
                          }).toList(),
                        ),
                      ),
              ),
              const SizedBox(height: 20),
              if (selected.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDark,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Selecione ao menos 1 ingrediente acima para ver os drinks que você já pode preparar ou que estão quase prontos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              else ...[
                _MatchSection(
                  title: 'Prontos para preparar (${matches.readyNow.length})',
                  accentColor: AppTheme.neonCyan,
                  items: matches.readyNow,
                  emptyMessage: 'Nenhum drink 100% completo com esses itens ainda.',
                  provider: provider,
                ),
                const SizedBox(height: 18),
                _MatchSection(
                  title: 'Quase prontos - faltam 1 ou 2 (${matches.almostReady.length})',
                  accentColor: AppTheme.neonAmber,
                  items: matches.almostReady,
                  emptyMessage: 'Nenhuma receita a 1 ou 2 itens de distância.',
                  provider: provider,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MatchSection extends StatelessWidget {
  final String title;
  final Color accentColor;
  final List<IngredientMatch> items;
  final String emptyMessage;
  final BarProvider provider;

  const _MatchSection({
    required this.title,
    required this.accentColor,
    required this.items,
    required this.emptyMessage,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: accentColor,
          ),
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Text(
            emptyMessage,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          )
        else
          ...items.map((IngredientMatch match) {
            final Drink drink = match.drink;
            return DrinkCard(
              drink: drink,
              matchInfo: match,
              isFavorite: provider.favoriteIds.contains(drink.id),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DrinkDetailScreen(drink: drink),
                  ),
                );
              },
              onFavoriteToggle: () => provider.toggleFavorite(drink.id),
            );
          }),
      ],
    );
  }
}