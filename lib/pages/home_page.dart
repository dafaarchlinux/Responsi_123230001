import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/food_provider.dart';
import 'login_page.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  TabController? _tabController;
  final List<String> _categories = ['Beef', 'Chicken', 'Pork'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    
    _tabController!.addListener(() {
      if (!_tabController!.indexIsChanging) {
        _fetchCategoryData();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCategoryData();
      context.read<FoodProvider>().loadFavorites();
    });
  }

  void _fetchCategoryData() {
    final currentCategory = _categories[_tabController!.index];
    context.read<FoodProvider>().loadMealsByCategory(currentCategory);
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final foodProvider = context.watch<FoodProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        title: Text('Halo, ${authProvider.username}'), // Mengikuti Soal: Tampilkan [username]
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: _currentIndex == 0 
          ? _buildFoodPage(foodProvider) 
          : _buildFavoritePage(foodProvider),
      bottomNavigationBar: BottomNavigationBar( // Mengikuti Soal: Bottom Navigation Bar
        currentIndex: _currentIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 1) {
            context.read<FoodProvider>().loadFavorites();
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.fastfood),
            label: 'Food',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorite',
          ),
        ],
      ),
    );
  }

  Widget _buildFoodPage(FoodProvider foodProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'Daftar Makanan',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
          ),
        ),
        TabBar( // Mengikuti Soal: Kategori di bagian atas (Beef, Chicken, Pork)
          controller: _tabController,
          tabs: _categories.map((cat) => Tab(text: cat)).toList(),
          labelColor: Colors.teal,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.teal,
        ),
        Expanded(
          child: foodProvider.isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.teal))
              : foodProvider.errorMessage.isNotEmpty
                  ? Center(child: Text(foodProvider.errorMessage))
                  : ListView.builder(
                      itemCount: foodProvider.meals.length,
                      itemBuilder: (context, index) {
                        final meal = foodProvider.meals[index];
                        final isFav = foodProvider.isFavorite(meal.idMeal);

                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          elevation: 2,
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                meal.strMealThumb, // Mengikuti Soal: Tampilkan strMealThumb
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              meal.strMeal, // Mengikuti Soal: Tampilkan strMeal
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(meal.strCountry), // Mengikuti Soal: Tampilkan strCountry
                            trailing: IconButton( // Mengikuti Soal: Tombol Favorit
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.red : Colors.grey,
                              ),
                              onPressed: () {
                                foodProvider.toggleFavorite(meal);
                              },
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetailPage(idMeal: meal.idMeal),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildFavoritePage(FoodProvider foodProvider) {
    if (foodProvider.favorites.isEmpty) {
      return const Center(
        child: Text('Belum ada makanan favorit.'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Makanan Favorit Kamu',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: foodProvider.favorites.length,
            itemBuilder: (context, index) {
              final meal = foodProvider.favorites[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 2,
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      meal.strMealThumb,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(
                    meal.strMeal,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(meal.strCountry),
                  trailing: IconButton( // Mengikuti Soal: Fitur Hapus dari Favorit
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      foodProvider.removeFavorite(meal.idMeal);
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(idMeal: meal.idMeal),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
