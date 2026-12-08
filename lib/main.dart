import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/bar_provider.dart';
import 'screens/favorites_screen.dart';
import 'screens/fridge_screen.dart';
import 'screens/home_screen.dart';
import 'services/cocktail_api_service.dart';
import 'core/utils/ingredient_translator.dart';
import 'models/drink.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BarDeBolsoApp());
}

class BarDeBolsoApp extends StatelessWidget {
  const BarDeBolsoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BarProvider()..loadFavorites(),
      child: MaterialApp(
        title: 'Bar de Bolso',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const _MainShell(),
      ),
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    FridgeScreen(),
    FavoritesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialCatalog());
  }

 Future<void> _loadInitialCatalog() async {
    final BarProvider provider = context.read<BarProvider>();
    final CocktailApiService service = CocktailApiService();

    provider.setLoading(true);
    await IngredientTranslator.loadFromAsset();
    final List<Drink> drinks = await service.fetchCatalog();
    provider.setDrinks(drinks);
    provider.setLoading(false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.kitchen_outlined),
            selectedIcon: Icon(Icons.kitchen),
            label: 'Geladeira',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}