import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_model.dart';

class ApiService {
  final String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // Mengambil daftar makanan berdasarkan kategori (Beef, Chicken, Pork)
  Future<List<FoodModel>> fetchMealsByCategory(String category) async {
    final response = await http.get(Uri.parse('$_baseUrl/filter.php?c=$category'));
    
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      if (data['meals'] != null) {
        final List<dynamic> mealList = data['meals'];
        return mealList.map((json) => FoodModel.fromJson(json)).toList();
      }
    }
    return [];
  }

  // Mengambil detail lengkap makanan untuk mendapatkan strInstructions, strArea/strCountry, dll.
  Future<FoodModel?> fetchMealDetail(String idMeal) async {
    final response = await http.get(Uri.parse('$_baseUrl/lookup.php?i=$idMeal'));
    
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      if (data['meals'] != null && data['meals'].isNotEmpty) {
        return FoodModel.fromJson(data['meals'][0]);
      }
    }
    return null;
  }
}
