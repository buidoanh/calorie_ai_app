import 'dart:io';
import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../services/database_service.dart';
import '../services/gemini_service.dart';

class CalorieProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  
  // LƯU Ý BẢO MẬT: Đã xóa API Key trước khi đẩy lên GitHub.
  // Hãy dán lại API Key của bạn vào đây khi chạy local.
  static const String _apiKey = "YOUR_GEMINI_API_KEY_HERE";
  
  final GeminiService _gemini = GeminiService(_apiKey);

  List<FoodItem> _foodItems = [];
  bool _isLoading = false;

  List<FoodItem> get foodItems => _foodItems;
  bool get isLoading => _isLoading;
  GeminiService get geminiService => _gemini;

  Future<void> fetchItems() async {
    _isLoading = true;
    notifyListeners();
    _foodItems = await _db.getFoodItems();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addFoodItem(FoodItem item) async {
    await _db.insertFoodItem(item);
    await fetchItems();
  }

  Future<void> deleteFoodItem(int id) async {
    await _db.deleteFoodItem(id);
    await fetchItems();
  }

  Future<Map<String, dynamic>> scanFood(File imageFile) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _gemini.analyzeFoodImage(imageFile);
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  double get totalCaloriesToday {
    final now = DateTime.now();
    return _foodItems
        .where((item) =>
            item.dateTime.year == now.year &&
            item.dateTime.month == now.month &&
            item.dateTime.day == now.day)
        .fold(0.0, (sum, item) => sum + item.calories);
  }
}
