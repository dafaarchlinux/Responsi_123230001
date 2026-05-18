import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/food_model.dart';
import '../services/api_service.dart';

class DetailPage extends StatefulWidget {
  final String idMeal;

  const DetailPage({super.key, required this.idMeal});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final ApiService _apiService = ApiService();

  Future<void> _launchUrl(String urlString) async {
    if (urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka tautan: $urlString')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        title: const Text('Detail Makanan'),
      ),
      body: FutureBuilder<FoodModel?>(
        future: _apiService.fetchMealDetail(widget.idMeal),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.teal));
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Gagal memuat detail makanan.'));
          }

          final meal = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect( // Mengikuti Soal: Tampilkan strMealThumb
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    meal.strMealThumb,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
                Text( // Mengikuti Soal: Tampilkan strMeal
                  meal.strMeal,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                ),
                const SizedBox(height: 8),
                Text( // Mengikuti Soal: Tampilkan strCategory
                  'Kategori: ${meal.strCategory}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                Text( // Mengikuti Soal: Tampilkan strArea secara eksplisit
                  'Area: ${meal.strArea}',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                const Text( // Mengikuti Soal: Tampilkan strInstructions
                  'Instruksi Memasak',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                ),
                const SizedBox(height: 8),
                Text(
                  meal.strInstructions,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 24),
                if (meal.strSource.isNotEmpty) // Mengikuti Soal: Tombol menuju website source (strSource)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _launchUrl(meal.strSource),
                      icon: const Icon(Icons.open_in_browser, color: Colors.teal),
                      label: const Text('Buka Sumber Resep', style: TextStyle(color: Colors.teal)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Colors.teal),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
