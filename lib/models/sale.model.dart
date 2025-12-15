import 'associate_model.dart';

class Sale {
  final String id;
  final dynamic associateId; // Puede ser String o Map (Associate completo)
  final List<SaleProduct> products;
  final double total;
  final DateTime date;
  final String status;
  final String? paymentMethod;

  Sale({
    required this.id,
    required this.associateId,
    required this.products,
    required this.total,
    required this.date,
    this.status = 'completed',
    this.paymentMethod,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['_id'] ?? json['id'] ?? '',
      associateId: json['associateId'], // Puede ser String o Object
      products: json['products'] != null
          ? (json['products'] as List)
              .map((p) => SaleProduct.fromJson(p))
              .toList()
          : [],
      total: (json['total'] ?? 0).toDouble(),
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      status: json['status'] ?? 'completed',
      paymentMethod: json['paymentMethod'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'associateId': associateId is Map 
          ? (associateId['_id'] ?? associateId['id']) 
          : associateId,
      'products': products.map((p) => p.toJson()).toList(),
      'total': total,
      'date': date.toIso8601String(),
      'status': status,
      'paymentMethod': paymentMethod,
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
}

class SaleProduct {
  final String name;
  final int quantity;
  final double price;

  SaleProduct({
    required this.name,
    required this.quantity,
    required this.price,
  });

  factory SaleProduct.fromJson(Map<String, dynamic> json) {
    return SaleProduct(
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
    };
  }

  double get subtotal => quantity * price;
}