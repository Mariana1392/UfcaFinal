class Referral {
  final String fullName;
  final String id;
  final dynamic referrerId; // 👈 MUY IMPORTANTE
  final dynamic referredId; // 👈 MUY IMPORTANTE
  final DateTime date;
  final String status;
  final double? bonus;

  Referral({
    required this.fullName,
    required this.id,
    required this.referrerId,
    required this.referredId,
    required this.date,
    required this.status,
    this.bonus,
  });

  factory Referral.fromJson(Map<String, dynamic> json) {
    return Referral(
      fullName: json['fullName'] ?? 'N/A',
      id: json['_id'],
      referrerId: json['referrerId'], // NO String
      referredId: json['referredId'], // NO String
      date: DateTime.parse(json['date']),
      status: json['status'],
      bonus: json['bonus'] != null ? (json['bonus'] as num).toDouble() : null,
    );
  }
}
