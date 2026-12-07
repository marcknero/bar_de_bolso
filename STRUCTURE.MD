STRUCTURE.md — Guia de Arquitetura e Manutenção (Bar de Bolso)

Este documento descreve a organização atual do projeto **Bar de Bolso** em Flutter, o fluxo de dados entre camadas, dependências e convenções para facilitar manutenções futuras e leitura automatizada por agentes de IA.

---

## 1. Visão Geral da Arquitetura

O projeto adota uma arquitetura em camadas simples e previsível, adequada ao escopo acadêmico e pronta para expansão:

* **UI (`screens/` e `widgets/`):** componentes visuais reativos que consomem `BarProvider`.
* **Estado e Regras de Negócio Client-Side (`providers/`):** centraliza o catálogo carregado, lista única de ingredientes normalizados, filtro textual da lista de ingredientes, seleção da geladeira, algoritmo de cruzamento (`evaluateFridgeMatches`) e favoritos persistidos.
* **Serviços de Dados (`services/`):** abstrai a busca na API REST (`TheCocktailDB`) e o fallback para JSON local (`assets/data/cocktails_fallback.json`).
* **Modelos de Domínio (`models/`):** `Drink` e `IngredientMatch`.
* **Tema (`core/theme/`):** definições de cores e estilos do Dark Mode com acentos neon (`AppTheme`).

---

## 2. Dependências Principais

* `flutter` (SDK)
* `http`: requisições HTTP com timeout para `https://www.thecocktaildb.com/api/json/v1/1/`.
* `provider`: gerenciamento de estado reativo via `ChangeNotifier`.
* `shared_preferences`: persistência local de IDs de drinks favoritos (`favorite_drink_ids`).

> **Asset esperado no `pubspec.yaml`:** `assets/data/cocktails_fallback.json` (registrado sob `flutter: assets:`).

---

## 3. Árvore de Arquivos e Responsabilidades

```text
bar_de_bolso/
├── assets/
│   └── data/
│       └── cocktails_fallback.json        # Fallback local no formato {"drinks": [...]}
├── lib/
│   ├── main.dart                          # Entrypoint, BarProvider, MaterialApp e _MainShell (3 abas)
│   ├── core/
│   │   └── theme/
│   │       └── app_theme.dart             # Cores neon, ThemeData darkTheme, Input, Chip e NavigationBar
│   ├── models/
│   │   ├── drink.dart                     # Modelo Drink e parser Drink.fromCocktailDbJson
│   │   └── ingredient_match.dart          # Modelo IngredientMatch (available/missing/isReadyNow/missingCount)
│   ├── services/
│   │   └── cocktail_api_service.dart      # CocktailApiService: busca na API + fallback JSON local
│   ├── providers/
│   │   └── bar_provider.dart              # Estado global: drinks, ingredientes, filtro, matching e favoritos
│   ├── screens/
│   │   ├── home_screen.dart               # Catálogo, filtro por categoria e busca por nome/ingrediente
│   │   ├── fridge_screen.dart             # Filtro de ingredientes por digitação + resultados Pronto/Quase pronto
│   │   ├── drink_detail_screen.dart       # Detalhes do drink, disponibilidade de itens e preparo
│   │   └── favorites_screen.dart          # Lista de drinks favoritos salvos localmente
│   └── widgets/
│       └── drink_card.dart                # Card reutilizável de drink + badge de match/faltantes + favorito
├── README.md
└── STRUCTURE.md

```

---

## 4. Detalhamento dos Módulos e Contratos

### `lib/models/drink.dart`

* Campos principais: `id`, `name`, `category`, `isAlcoholic`, `instructions`, `thumbnailUrl`, `ingredients` (`List<String>`), `measures` (`List<String>`).
* `Drink.fromCocktailDbJson(Map<String, dynamic> json)`:
* Itera sobre `strIngredient1..15` e `strMeasure1..15`.
* Normaliza ingredientes com `.trim().toLowerCase()` para evitar inconsistências de caixa ou espaços no cruzamento.



### `lib/models/ingredient_match.dart`

* Encapsula o resultado do cruzamento de um `Drink` contra os ingredientes selecionados:
* `availableIngredients`
* `missingIngredients`
* `isReadyNow` (`missingIngredients.isEmpty`)
* `missingCount` (`missingIngredients.length`)



### `lib/services/cocktail_api_service.dart`

* `fetchCatalog({List<String> searchTerms})`:
* Consulta `search.php?s=<termo>` com timeout de 8s para cada termo e consolida drinks únicos por `idDrink`.
* Em caso de `TimeoutException`, falha de rede ou retorno vazio, delega para `_loadFallbackDrinks()`.


* `_loadFallbackDrinks()`:
* Lê `assets/data/cocktails_fallback.json` via `rootBundle.loadString`, valida estrutura `{"drinks": [...]}` e converte para `List<Drink>`.



### `lib/providers/bar_provider.dart`

* Estado gerenciado:
* `_allDrinks` (`List<Drink>`)
* `_allIngredients` (`List<String>` ordenado alfabeticamente, extraído de todos os drinks)
* `_selectedIngredients` (`Set<String>`)
* `_favoriteIds` (`Set<String>`)
* `_ingredientSearchQuery` (`String`)
* `_isLoading` (`bool`) e `_errorMessage` (`String?`)


* Getters e métodos principais:
* `filteredIngredients`: filtra `_allIngredients` contendo `_ingredientSearchQuery` (case-insensitive).
* `updateIngredientSearchQuery(String query)`
* `toggleIngredient(String ingredient)` e `clearSelectedIngredients()`
* `evaluateFridgeMatches({int maxMissing = 2})`: retorna record `({List<IngredientMatch> readyNow, List<IngredientMatch> almostReady})`, ordenando `almostReady` por `missingCount` crescente.
* `loadFavorites()` e `toggleFavorite(String drinkId)`: sincroniza com `SharedPreferences`.



### `lib/screens/` e `lib/widgets/drink_card.dart`

* `_MainShell` (`lib/main.dart`): usa `IndexedStack` com `NavigationBar` contendo **Catálogo** (`HomeScreen`), **Geladeira** (`FridgeScreen`) e **Favoritos** (`FavoritesScreen`).
* `FridgeScreen`: combina campo de digitação (`TextField`) para reduzir as opções de ingredientes, `InputChip` para itens selecionados, `FilterChip` para opções filtradas e seções de receitas prontas e quase prontas.
* `DrinkDetailScreen`: consulta `BarProvider.selectedIngredients` para sinalizar visualmente quais ingredientes o usuário já possui na geladeira.

---

## 5. Diretrizes para Futuras Modificações e Agentes de IA

1. **Manter normalização de ingredientes:** qualquer novo filtro ou adição de ingrediente deve usar `.trim().toLowerCase()` para manter compatibilidade com `BarProvider._selectedIngredients` e `Drink.ingredients`.
2. **Preservar o fallback offline:** não remover `_loadFallbackDrinks()` nem quebrar o contrato `{"drinks": [...]}` do JSON local.
3. **Respeitar o `BarProvider` como fonte única de verdade:** evitar duplicar lógica de cruzamento de arrays dentro de widgets/telas; expor métodos ou getters no `BarProvider`.
4. **Manter consistência visual:** usar tokens de `AppTheme` (`bgDark`, `surfaceDark`, `surfaceElevated`, `neonCyan`, `neonAmber`, `neonPink`) ao criar novas telas ou componentes.
5. **Ao editar código Dart em respostas:** manter tipos genéricos explícitos (`List>`, `Map<String, Drink>`, etc.) e verificar imports relativos dentro de `lib/`.
