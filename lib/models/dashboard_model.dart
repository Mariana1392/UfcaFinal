import 'sale.model.dart';
// models/dashboard_model.dart
class DashboardData {
  final int totalAssociates;
  final double totalSavings;
  final double totalCredits;
  final double totalSales;
  final int activeCredits;
  final List<Sale> recentSales;

  DashboardData({
    required this.totalAssociates,
    required this.totalSavings,
    required this.totalCredits,
    required this.totalSales,
    required this.activeCredits,
    this.recentSales = const [],
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalAssociates: json['totalAssociates'] ?? 0,
      totalSavings: (json['totalSavings'] ?? 0).toDouble(),
      totalCredits: (json['totalCredits'] ?? 0).toDouble(),
      totalSales: (json['totalSales'] ?? 0).toDouble(),
      activeCredits: json['activeCredits'] ?? 0,
      recentSales: json['recentSales'] != null
          ? (json['recentSales'] as List)
              .map((s) => Sale.fromJson(s))
              .toList()
          : [],
    );
  }
}