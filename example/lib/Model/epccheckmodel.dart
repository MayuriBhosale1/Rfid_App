class EpcCheckModel {
  final String productName;
  final String epcCode;
  final int? quantity;
  final bool available;

  EpcCheckModel({
    required this.productName,
    required this.epcCode,
    this.quantity,
    required this.available,
  });

  factory EpcCheckModel.fromJson(Map<String, dynamic> json) {
    return EpcCheckModel(
      productName: json['product_name'] ?? '',
      epcCode: json['epc_code'] ?? '',
      quantity: json['quantity'],
      available: json['available'] ?? false,
    );
  }
}
