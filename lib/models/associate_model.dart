class Associate {
  final String id;
  final dynamic userId; // Puede ser String o Map
  final String associateNumber;
  final String identification;
  final String? address;
  final String? city;
  final DateTime joinDate;
  final String status;

  Associate({
    required this.id,
    this.userId,
    required this.associateNumber,
    required this.identification,
    this.address,
    this.city,
    required this.joinDate,
    this.status = 'active',
  });

  factory Associate.fromJson(Map<String, dynamic> json) {
    return Associate(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'], // Puede ser String o Object
      associateNumber: json['associateNumber'] ?? '',
      identification: json['identification'] ?? '',
      address: json['address'],
      city: json['city'],
      joinDate: json['joinDate'] != null
          ? DateTime.parse(json['joinDate'])
          : DateTime.now(),
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId is Map ? userId['_id'] ?? userId['id'] : userId,
      'associateNumber': associateNumber,
      'identification': identification,
      'address': address,
      'city': city,
      'joinDate': joinDate.toIso8601String(),
      'status': status,
    };
  }
  
  String getUserIdString() {
    if (userId == null) return '';
    if (userId is String) return userId;
    if (userId is Map) return userId['_id'] ?? userId['id'] ?? '';
    return '';
  }
}