import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/calorie_provider.dart';
import '../models/food_item.dart';
import 'package:animate_do/animate_do.dart';

class FoodScannerScreen extends StatefulWidget {
  @override
  _FoodScannerScreenState createState() => _FoodScannerScreenState();
}

class _FoodScannerScreenState extends State<FoodScannerScreen> {
  File? _image;
  final picker = ImagePicker();
  Map<String, dynamic>? _scanResult;
  bool _isScanning = false;

  Future getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _scanResult = null;
      });
      _analyzeImage();
    }
  }

  Future<void> _analyzeImage() async {
    if (_image == null) return;

    setState(() {
      _isScanning = true;
    });

    try {
      final provider = Provider.of<CalorieProvider>(context, listen: false);
      final result = await provider.scanFood(_image!);
      setState(() {
        _scanResult = result;
        _isScanning = false;
      });
    } catch (e) {
      setState(() {
        _isScanning = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi phân tích hình ảnh: $e')),
      );
    }
  }

  void _saveFoodItem() {
    if (_scanResult == null) return;

    final newItem = FoodItem(
      name: _scanResult!['name'],
      calories: (_scanResult!['calories'] as num).toDouble(),
      protein: (_scanResult!['protein'] as num).toDouble(),
      carbs: (_scanResult!['carbs'] as num).toDouble(),
      fat: (_scanResult!['fat'] as num).toDouble(),
      details: _scanResult!['details'],
      dateTime: DateTime.now(),
      imagePath: _image?.path,
    );

    Provider.of<CalorieProvider>(context, listen: false).addFoodItem(newItem);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu thông tin món ăn!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Máy quét thực phẩm')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _showPicker(context),
                child: Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF4CAF50), width: 2),
                  ),
                  child: _image == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, size: 50, color: Color(0xFF4CAF50)),
                            SizedBox(height: 10),
                            Text('Chạm để chụp hoặc chọn ảnh'),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.file(_image!, fit: BoxFit.cover),
                        ),
                ),
              ),
              const SizedBox(height: 30),
              if (_isScanning)
                const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 10),
                    Text('AI đang phân tích món ăn của bạn...'),
                  ],
                ),
              if (_scanResult != null)
                FadeInUp(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildResultCard(),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _saveFoodItem,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: const Text('Lưu vào nhật ký', style: TextStyle(color: Colors.white, fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _scanResult!['name'] ?? 'Không xác định',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF4CAF50)),
            ),
            const Divider(),
            const SizedBox(height: 10),
            _buildNutrientRow('Lượng calo', '${_scanResult!['calories']} kcal', Icons.local_fire_department, Colors.orange),
            _buildNutrientRow('Chất đạm (Protein)', '${_scanResult!['protein']}g', Icons.fitness_center, Colors.red),
            _buildNutrientRow('Carbs', '${_scanResult!['carbs']}g', Icons.bakery_dining, Colors.blue),
            _buildNutrientRow('Chất béo (Fat)', '${_scanResult!['fat']}g', Icons.opacity, Colors.yellow[700]!),
            const SizedBox(height: 15),
            const Text('Chi tiết:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(_scanResult!['details'] ?? '', style: TextStyle(color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 16)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showPicker(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: const Text('Thư viện ảnh'),
                    onTap: () {
                      getImage(ImageSource.gallery);
                      Navigator.of(context).pop();
                    }),
                ListTile(
                  leading: const Icon(Icons.photo_camera),
                  title: const Text('Máy ảnh'),
                  onTap: () {
                    getImage(ImageSource.camera);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        });
  }
}
