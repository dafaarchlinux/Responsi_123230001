import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/food_model.dart';
import '../services/api_service.dart';

class FoodProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<FoodModel> _meals = [];
  bool _isLoading = false;
  String _errorMessage = '';
  List<FoodModel> _favorites = [];
  final String _boxName = 'favorite_box';

  List<FoodModel> get meals => _meals;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  List<FoodModel> get favorites => _favorites;

  Future<void> loadMealsByCategory(String category) async {
    _isLoading = true;
    _errorMessage = '';
    _meals = [];
    notifyListeners();

    try {
      // 1. Ambil list makanan dasar dari filter kategori API
      final basicMeals = await _apiService.fetchMealsByCategory(category);
      
      if (basicMeals.isEmpty) {
        _errorMessage = 'Tidak ada makanan yang ditemukan';
        _isLoading = false;
        notifyListeners();
        return;
      }

      // 2. SOLUSI SAKTI: Ambil detail lengkap untuk semua makanan secara paralel.
      // Ini menghentikan bug infinite loop API pada widget build.
      final detailFutures = basicMeals.map((meal) => _apiService.fetchMealDetail(meal.idMeal));
      final detailMeals = await Future.wait(detailFutures);

      // 3. Masukkan data valid yang sudah lengkap komponen negaranya
      _meals = detailMeals.whereType<FoodModel>().toList();
    } catch (e) {
      _errorMessage = 'Gagal memuat data: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void loadFavorites() {
    final box = Hive.box(_boxName);
    final List<dynamic> rawData = box.values.toList();
    
    _favorites = rawData.map((item) {
      final Map<String, dynamic> json = Map<String, dynamic>.from(item);
      return FoodModel.fromJson(json);
    }).toList();
    
    notifyListeners();
  }

  bool isFavorite(String idMeal) {
    return _favorites.any((element) => element.idMeal == idMeal);
  }

  Future<void> toggleFavorite(FoodModel meal) async {
    final box = Hive.box(_boxName);
    
    if (isFavorite(meal.idMeal)) {
      _favorites.removeWhere((element) => element.idMeal == meal.idMeal);
      await box.delete(meal.idMeal);
    } else {
      _favorites.add(meal);
      await box.put(meal.idMeal, meal.toJson());
    }
    notifyListeners();
  }

  Future<void> removeFavorite(String idMeal) async {
    final box = Hive.box(_boxName);
    _favorites.removeWhere((element) => element.idMeal == idMeal);
    await box.delete(idMeal);
    notifyListeners();
  }
}
