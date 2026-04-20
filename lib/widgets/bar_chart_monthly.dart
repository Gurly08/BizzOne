import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/monthlydata_model.dart';
import '../utils/formatter.dart';

class BarChartMonthly extends StatelessWidget {
  final List<MonthlySalesData> monthlyData;
  final List<Color> colorPalette;

  const BarChartMonthly({
    super.key,
    required this.monthlyData,
    this.colorPalette = const [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
    ],
  });

  @override
  Widget build(BuildContext context) {
    final data = monthlyData.first;
    final categories = data.categorySales.keys.toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final category = categories[group.x.toInt()];
              final value = rod.toY;
              return BarTooltipItem(
                '$category\n${formatter.format(value)}',
                const TextStyle(color: Colors.black),
              );
            },
          ),
          enabled: true,
        ),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < categories.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      categories[index],
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups:
            categories.asMap().entries.map((entry) {
              final idx = entry.key;
              final category = entry.value;
              return BarChartGroupData(
                x: idx,
                barRods: [
                  BarChartRodData(
                    toY: data.categorySales[category] ?? 0,
                    color: colorPalette[idx % colorPalette.length],
                    width: 20,
                  ),
                ],
              );
            }).toList(),
      ),
    );
  }
}
