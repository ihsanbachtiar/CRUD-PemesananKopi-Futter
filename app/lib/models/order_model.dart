class Order {
  final int? id;
  final String customerName;
  final String coffeeType;
  final int quantity;
  final String? notes;
  final String status;

  Order({
    this.id,
    required this.customerName,
    required this.coffeeType,
    required this.quantity,
    this.notes,
    required this.status,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      customerName: json['customer_name'],
      coffeeType: json['coffee_type'],
      quantity: json['quantity'],
      notes: json['notes'],
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'customer_name': customerName,
      'coffee_type': coffeeType,
      'quantity': quantity,
      'notes': notes ?? '',
      'status': status,
    };
  }

  Order copyWith({
    int? id,
    String? customerName,
    String? coffeeType,
    int? quantity,
    String? notes,
    String? status,
  }) {
    return Order(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      coffeeType: coffeeType ?? this.coffeeType,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      status: status ?? this.status,
    );
  }
}
