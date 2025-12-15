import 'associate_model.dart';

class Credit {
  final String id;
  final dynamic associateId; // Puede ser String o Map (Associate completo)
  final double amount;
  final double interestRate;
  final int term;
  final double monthlyPayment;
  final double balance;
  final String status;
  final String? description;
  final DateTime? approvalDate;
  final DateTime createdAt;

  Credit({
    required this.id,
    required this.associateId,
    required this.amount,
    required this.interestRate,
    required this.term,
    required this.monthlyPayment,
    required this.balance,
    required this.status,
    this.description,
    this.approvalDate,
    required this.createdAt,
  });

  factory Credit.fromJson(Map<String, dynamic> json) {
    return Credit(
      id: json['_id'] ?? json['id'] ?? '',
      associateId: json['associateId'], // Puede ser String o Object
      amount: (json['amount'] ?? 0).toDouble(),
      interestRate: (json['interestRate'] ?? 0).toDouble(),
      term: json['term'] ?? 0,
      monthlyPayment: (json['monthlyPayment'] ?? 0).toDouble(),
      balance: (json['balance'] ?? json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? 'active',
      description: json['description'],
      approvalDate: json['approvalDate'] != null 
          ? DateTime.parse(json['approvalDate']) 
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'associateId': associateId is Map 
          ? (associateId['_id'] ?? associateId['id']) 
          : associateId,
      'amount': amount,
      'interestRate': interestRate,
      'term': term,
      'monthlyPayment': monthlyPayment,
      'balance': balance,
      'status': status,
      'description': description,
      'approvalDate': approvalDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Obtener el Associate completo
  Associate? getAssociate() {
    if (associateId is Map) {
      try {
        return Associate.fromJson(associateId as Map<String, dynamic>);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  // Obtener nombre del asociado
  String getAssociateName() {
    final associate = getAssociate();
    if (associate != null) {
      // Si tiene userId poblado
      if (associate.userId is Map) {
        final user = associate.userId as Map<String, dynamic>;
        final firstName = user['firstName'] ?? '';
        final lastName = user['lastName'] ?? '';
        return '$firstName $lastName'.trim();
      }
      return associate.associateNumber;
    }
    return 'N/A';
  }

  // Obtener número de asociado
  String getAssociateNumber() {
    final associate = getAssociate();
    return associate?.associateNumber ?? 'N/A';
  }

  String getAssociateIdString() {
    if (associateId == null) return '';
    if (associateId is String) return associateId;
    if (associateId is Map) return associateId['_id'] ?? associateId['id'] ?? '';
    return '';
  }

  // Calcular progreso del pago
  double getPaymentProgress() {
    if (amount <= 0) return 0;
    return ((amount - balance) / amount).clamp(0.0, 1.0);
  }
}