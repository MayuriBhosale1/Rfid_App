//  class ProductModel {
//   final List<ProductDetailModel> products;
//   final String status;

//   ProductModel({required this.products, required this.status});

//   factory ProductModel.fromJson(Map<String, dynamic> json) {
//     var status = json['status'] as String;

//     var list = json['data'] as List<dynamic>;
//     List<ProductDetailModel> productList =
//         list.map((i) => ProductDetailModel.fromJson(i)).toList();

//     return ProductModel(
//       products: productList,
//       status: status,
//     );
//   }
// }

// class ProductDetailModel {
//   final String name;
//   final List<String> epcs;
//   final int totalQuantity;
//   int scannedCount;

//   ProductDetailModel({
//     required this.name,
//     required this.epcs,
//     required this.totalQuantity,
//     this.scannedCount = 0,
//   });

//   factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
//     return ProductDetailModel(
//       name: json['name'] ?? '',
//       epcs: List<String>.from(json['epcs'] ?? []),
//       totalQuantity: json['totalQuantity'] ?? 0,
//       scannedCount: json['scannedCount'] ?? 0,
//     );
//   }
// }

class ProductDetailModel {
  // final String name;
  final String product_name;
  //final List<String> epcs;
  final List<String> epc_code;
  // final int totalQuantity;
  final int count;
  final int scannedCount; // This will be calculated on frontend

  ProductDetailModel({
    // required this.name,
    required this.product_name,
    //required this.epcs,
    required this.epc_code,
    //required this.totalQuantity,
    required this.count,
    required this.scannedCount,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailModel(
      // name: json['name'] ?? '',
      product_name: json['product_name'] ?? '',
      // epcs: List<String>.from(json['epcs'] ?? []),
      epc_code: List<String>.from(json['epc_code'] ?? []),
      // totalQuantity: json['totalQuantity'] ?? 0,
      count: json['count'] ?? 0,
      scannedCount: json['scannedCount'] ?? 0,
    );
  }
}
