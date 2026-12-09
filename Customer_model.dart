class CustomerModel {
  final String? id;
  final String name;
  final String? phone;
  final DateTime createdAt;

  const CustomerModel({
    this.id,
    required this.name,
    this.phone,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    final rawCreatedAt = map['created_at']?.toString();
    final parsedCreatedAt =
        rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null;

    return CustomerModel(
      id: map['id']?.toString(),
      name: map['name']?.toString() ?? '',
      phone: map['phone']?.toString(),
      createdAt: parsedCreatedAt ?? DateTime.now(),
    );
  }
}
