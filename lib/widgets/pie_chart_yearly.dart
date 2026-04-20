import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../utils/formatter.dart';
import '../models/yeardata_model.dart';

class PieChartYearly extends StatelessWidget {
  final YearlyProgressData yearlyData;
  final Function(int month) onMonthTap;
  
  const PieChartYearly({
    super.key, 
    required this.yearlyData,
    required this.onMonthTap,
  });

  @override
  Widget build(BuildContext context) {
    final completedMonths = yearlyData.monthlyProgress.entries
        .where((e) => e.value > 0)
        .toList();
    
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.3,
          child: PieChart(
            PieChartData(
              sections: _buildSections(completedMonths),
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
        ),
        // const SizedBox(height: 10),
        _buildProgressSummary(yearlyData.yearlyProgress),
        // const SizedBox(height: 16),
        _buildMonthlyDetails(yearlyData),
      ],
    );
  }

  // Data dummy untuk tahun 2024
  static YearlyProgressData get dummyData2024 {
    final monthlyProgress = {
      1: 85.0,
      2: 92.0,
      3: 78.0,
      4: 110.0,
      5: 65.0,
      6: 95.0,
    };

    final monthlyTargets = {
      1: 150000000.0, // <-- Ubah nilai menjadi double dengan '.0'
      2: 150000000.0,
      3: 150000000.0,
      4: 150000000.0,
      5: 150000000.0,
      6: 150000000.0,
    };

    // Isi 0 untuk bulan yang belum ada data
    for (var month = 7; month <= 12; month++) {
      monthlyProgress[month] = 0.0;
      monthlyTargets[month] = 150000000;
    }

    return YearlyProgressData(
      year: 2024,
      monthlyProgress: monthlyProgress,
      monthlyTargets: monthlyTargets,
    );
  }

  Widget _buildProgressSummary(double yearlyProgress) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bar_chart, color: Colors.blue),
          const SizedBox(width: 8),
          Text(
            'Total Progress: ${yearlyProgress.toStringAsFixed(1)}%',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyDetails(YearlyProgressData yearlyData) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: yearlyData.monthlyProgress.entries.map((entry) {
        final month = entry.key;
        final progress = entry.value;
        final target = yearlyData.monthlyTargets[month] ?? 0;
        final isTargetAchieved = progress >= 100;
        final hasData = progress > 0;
        
        return InkWell(
          onTap: () => onMonthTap(month),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(12),
            width: 110,
            decoration: BoxDecoration(
              color: hasData ? Colors.white : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
              boxShadow: hasData 
                  ? [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : null,
              border: Border.all(
                color: hasData
                    ? (isTargetAchieved 
                        ? Colors.green.withOpacity(0.5)
                        : Colors.grey.withOpacity(0.3))
                    : Colors.grey.withOpacity(0.1),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dateFormatter.format(DateTime(0, month)).split(' ')[1],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: hasData 
                        ? _getColorForMonth(month)
                        : Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Target: ${formatter.format(target)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: hasData ? Colors.grey : Colors.grey[400],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasData ? '${progress.toStringAsFixed(1)}%' : '-',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: hasData
                        ? (isTargetAchieved ? Colors.green : Colors.orange)
                        : Colors.grey,
                  ),
                ),
                if (hasData) ...[
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: progress / 100,
                    backgroundColor: Colors.grey[200],
                    color: isTargetAchieved ? Colors.green : Colors.orange,
                    minHeight: 4,
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  List<PieChartSectionData> _buildSections(List<MapEntry<int, double>> months) {
    return months.map((entry) {
      final month = entry.key;
      final progress = entry.value;
      final isTargetAchieved = progress >= 100;
      
      return PieChartSectionData(
        color: _getColorForMonth(month),
        value: progress,
        title: '${progress.toStringAsFixed(1)}%',
        radius: 22,
        titleStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: isTargetAchieved ? Colors.white : Colors.black,
        ),
        badgeWidget: _buildBadge(month, progress),
        badgePositionPercentageOffset: .98,
      );
    }).toList();
  }

  Widget _buildBadge(int month, double progress) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getColorForMonth(month),
          width: 2,
        ),
      ),
      child: Text(
        dateFormatter.format(DateTime(0, month)).split(' ')[1],
        style: TextStyle(
          fontSize: 10,
          color: _getColorForMonth(month),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getColorForMonth(int month) {
    final colors = [
      Colors.blue.withOpacity(0.8),
      Colors.green.withOpacity(0.8),
      Colors.orange.withOpacity(0.8),
      Colors.red.withOpacity(0.8),
      Colors.purple.withOpacity(0.8),
      Colors.teal.withOpacity(0.8),
      Colors.amber.withOpacity(0.8),
      Colors.indigo.withOpacity(0.8),
      Colors.lightBlue.withOpacity(0.8),
      Colors.lightGreen.withOpacity(0.8),
      Colors.deepOrange.withOpacity(0.8),
      Colors.pink.withOpacity(0.8),
    ];
    return colors[month - 1];
  }
}