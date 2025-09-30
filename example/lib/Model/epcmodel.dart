import 'package:rfid_c72_plugin_example/Model/epccheckmodel.dart';
import 'package:rfid_c72_plugin_example/Model/productmodel.dart';

class EPCDetailModel {
  final String epcCode;
  //final int shopId;
  //// final int rackId;
  //final int floorId;

  final String shopName;
  final String floorNumber;
  final String rackNumber;
  final bool available;
  final int totalCount;
  final int availableCount;
  final int missingCount;

  final List<ProductDetailModel> products;
  final List<EpcCheckModel> epc_check;

  EPCDetailModel({
    required this.epcCode,
    //// required this.shopId,
    // required this.rackId,
    // required this.floorId,
    required this.shopName,
    required this.floorNumber,
    required this.rackNumber,
    required this.available,
    required this.totalCount,
    required this.availableCount,
    required this.missingCount,
    required this.products,
    required this.epc_check,
  });

  factory EPCDetailModel.fromJson(Map<String, dynamic> json) {
    return EPCDetailModel(
      epcCode: json['epc_code'] ?? '',
      //// shopId: json['shopId'] ,
      // floorId: json['floorId'],
      //rackId: json['rackId'] ,
      shopName: json['shopName'] ?? '',
      floorNumber: json['floorNumber'] ?? '',
      rackNumber: json['rackNumber'] ?? '',
      available: json['available'] ?? false,
      totalCount: json['total_count'] ?? 0,
      availableCount: json['available_count'] ?? 0,
      missingCount: json['missing_count'] ?? 0,

      products: (json['products'] as List<dynamic>?)
              ?.map((e) => ProductDetailModel.fromJson(e))
              .toList() ??
          [],

      epc_check: (json['epc_check'] as List<dynamic>?)
              ?.map((e) => EpcCheckModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}
