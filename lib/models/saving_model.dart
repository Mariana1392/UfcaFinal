class Saving {
  final String id;
  final dynamic associateId; // Puede ser String o Map
  final double amount;
  final String type;
  final String? description;
  final DateTime date;
  final double balance;

  Saving({
    required this.id,
    required this.associateId,
    required this.amount,
    this.type = 'permanent',
    this.description,
    required this.date,
    this.balance = 0,
  });

  factory Saving.fromJson(Map<String, dynamic> json) {
    return Saving(
      id: json['_id'] ?? json['id'] ?? '',
      associateId: json['associateId'], // Puede ser String o Object
      amount: (json['amount'] ?? 0).toDouble(),
      type: json['type'] ?? 'permanent',
      description: json['description'],
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      balance: (json['balance'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'associateId': associateId is Map 
          ? (associateId['_id'] ?? associateId['id']) 
          : associateId,
      'amount': amount,
      'type': type,
      'description': description,
      'date': date.toIso8601String(),
      'balance': balance,
    };
  }
  
  String getAssociateIdString() {
    if (associateId == null) return '';
    if (associateId is String) return associateId;
    if (associateId is Map) return associateId['_id'] ?? associateId['id'] ?? '';
    return '';
  }
}
