import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calorie_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ProgressScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalorieProvider>(context);
    final foodItems = provider.foodItems;

    // Simple daily aggregation for the chart
    Map<String, double> dailyCalories = {};
    for (var item in foodItems) {
      String date = DateFormat('dd/MM').format(item.dateTime);
      dailyCalories[date] = (dailyCalories[date] ?? 0) + item.calories;
    }

    List<BarChartGroupData> barGroups = [];
    int index = 0;
    dailyCalories.forEach((date, calories) {
      barGroups.add(
        BarChartGroupData(
          x: index++,
          barRods: [
            BarChartRodData(
              toY: calories,
              color: const Color(0xFF4CAF50),
              width: 15,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Tiến độ tiêu thụ')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Biểu đồ Calo 7 ngày qua',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Container(
                height: 250,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5)),
                  ],
                ),
                child: barGroups.isEmpty 
                  ? const Center(child: Text('Chưa có dữ liệu biểu đồ'))
                  : BarChart(
                    BarChartData(
                      barGroups: barGroups,
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() < dailyCalories.keys.length) {
                                return Text(dailyCalories.keys.elementAt(value.toInt()), 
                                  style: const TextStyle(fontSize: 10));
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                    ),
                  ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Phân tích dinh dưỡng',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              _buildMacroStats(provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMacroStats(CalorieProvider provider) {
    double totalP = 0, totalC = 0, totalF = 0;
    for (var item in provider.foodItems) {
      totalP += item.protein;
      totalC += item.carbs;
      totalF += item.fat;
    }
    double total = totalP + totalC + totalF;
    if (total == 0) return const Center(child: Text('Chưa có dữ liệu phân tích'));

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildMacroRow('Protein', totalP, Colors.red, total),
            const SizedBox(height: 15),
            _buildMacroRow('Carbs', totalC, Colors.blue, total),
            const SizedBox(height: 15),
            _buildMacroRow('Fats', totalF, Colors.orange, total),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroRow(String label, double value, Color color, double total) {
    double percentage = value / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('${value.toStringAsFixed(1)}g (${(percentage * 100).toStringAsFixed(0)}%)'),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: color.withOpacity(0.1),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
        ),
      ],
    );
  }
}
