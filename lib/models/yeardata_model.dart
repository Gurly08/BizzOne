class YearlyProgressData {
  final int year;
  final Map<int, double> monthlyProgress;
  final Map<int, double> monthlyTargets;
  
  // Temporary field untuk backward compatibility
  @Deprecated('Use getters instead')
  final double? targetAmount;
  
  @Deprecated('Use getters instead')  
  final double? currentAmount;
  
  YearlyProgressData({
    required this.year,
    required this.monthlyProgress,
    required this.monthlyTargets,
    this.targetAmount, // Optional untuk existing code
    this.currentAmount, // Optional untuk existing code
  });
  
  double get yearlyProgress {
    // Prioritize new calculation, fallback to old
    if (targetAmount != null && targetAmount! > 0) {
      return ((currentAmount ?? 0) / targetAmount!) * 100;
    }
    
    final completedMonths = monthlyProgress.values.where((p) => p > 0).length;
    if (completedMonths == 0) return 0;
    return monthlyProgress.values.reduce((a, b) => a + b) / completedMonths;
  }
  
  // New getters
  double get calculatedTargetAmount {
    return monthlyTargets.values.fold(0.0, (sum, target) => sum + target);
  }
  
  double get calculatedCurrentAmount {
    double total = 0;
    monthlyTargets.forEach((month, target) {
      final progress = monthlyProgress[month] ?? 0;
      total += (target * progress / 100);
    });
    return total;
  }
  
  // Getters untuk PDF (gunakan yang ada atau calculation)
  double get targetAmountForPdf => targetAmount ?? calculatedTargetAmount;
  double get currentAmountForPdf => currentAmount ?? calculatedCurrentAmount;
}