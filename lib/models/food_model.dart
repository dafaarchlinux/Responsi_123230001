class FoodModel {
  final String idMeal;
  final String strMeal;
  final String strMealThumb;
  final String strCategory;
  final String strArea;
  final String strInstructions;
  final String strSource;
  final String strCountry; // Field eksplisit sesuai request soal

  FoodModel({
    required this.idMeal,
    required this.strMeal,
    required this.strMealThumb,
    this.strCategory = '',
    this.strArea = '',
    this.strInstructions = '',
    this.strSource = '',
    this.strCountry = '',
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    // API hanya menyediakan strArea, jadi kita salin nilainya ke strCountry
    final area = json['strArea'] ?? json['strCountry'] ?? '';
    return FoodModel(
      idMeal: json['idMeal'] ?? '',
      strMeal: json['strMeal'] ?? '',
      strMealThumb: json['strMealThumb'] ?? '',
      strCategory: json['strCategory'] ?? '',
      strArea: area,
      strCountry: area, // Otomatis terisi aman
      strInstructions: json['strInstructions'] ?? '',
      strSource: json['strSource'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMeal': idMeal,
      'strMeal': strMeal,
      'strMealThumb': strMealThumb,
      'strCategory': strCategory,
      'strArea': strArea,
      'strCountry': strCountry,
      'strInstructions': strInstructions,
      'strSource': strSource,
    };
  }
}
