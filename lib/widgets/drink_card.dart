import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/drink.dart';
import '../models/ingredient_match.dart';

class DrinkCard extends StatelessWidget {
  final Drink drink;
  final IngredientMatch? matchInfo;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const DrinkCard({
    super.key,
    required this.drink,
    this.matchInfo,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final missingCount = matchInfo?.missingCount;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 78,
                  height: 78,
                  child: drink.thumbnailUrl.isNotEmpty
                      ? Image.network(
                          drink.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imagePlaceholder(),
                        )
                      : _imagePlaceholder(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      drink.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${drink.category} • ${drink.isAlcoholic ? 'Alcoólico' : 'Sem Álcool'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    if (missingCount != null) ...[
                      const SizedBox(height: 8),
                      _MatchBadge(missingIngredients: matchInfo!.missingIngredients),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavoriteToggle,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? AppTheme.neonPink : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppTheme.surfaceElevated,
      alignment: Alignment.center,
      child: const Icon(Icons.local_bar, color: AppTheme.neonCyan, size: 28),
    );
  }
}

class _MatchBadge extends StatelessWidget {
  final List<String> missingIngredients;

  const _MatchBadge({required this.missingIngredients});

  @override
  Widget build(BuildContext context) {
    final isReady = missingIngredients.isEmpty;
    final badgeColor = isReady ? AppTheme.neonCyan : AppTheme.neonAmber;
    final label = isReady
        ? 'Pronto para preparar'
        : 'Falta ${missingIngredients.length}: ${missingIngredients.join(', ')}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: badgeColor,
        ),
      ),
    );
  }
}