// providers/target_provider.dart
import 'package:flutter/foundation.dart';

class TargetProvider with ChangeNotifier {
  final Map<int, Map<int, double>> _yearlyTargets = {}; // Key: tahun, Value: Map<bulan, target>
  
  void setMonthlyTarget(int year, int month, double target) {
    if (!_yearlyTargets.containsKey(year)) {
      _yearlyTargets[year] = {};
    }
    _yearlyTargets[year]![month] = target;
    notifyListeners();
  }
  
  double? getMonthlyTarget(int year, int month) {
    return _yearlyTargets[year]?[month];
  }
  
  Map<int, double> getYearlyTargets(int year) {
    return _yearlyTargets[year] ?? {};
  }
}