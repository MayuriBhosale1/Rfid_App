import 'dart:convert';
import 'package:rfid_c72_plugin_example/API/ApiRoute.dart';
import 'package:rfid_c72_plugin_example/Model/epcmodel.dart';
import 'package:rfid_c72_plugin_example/Model/floordmodel.dart';
import 'package:rfid_c72_plugin_example/Model/productmodel.dart';
import 'package:rfid_c72_plugin_example/Model/rackmodel.dart';
import 'package:rfid_c72_plugin_example/Model/shopmodel.dart';
import 'package:http/http.dart' as http;

class ApiUtil {
  ///Api for shop list

  // Future<ShopModel> get_product_shops([Map<String, dynamic>? params]) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse('$baseUrl/api/product_shops'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode(params ?? {}),
  //     );
  //     print(' Shop API response body: ${response.body}');

  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       return ShopModel.fromJson(data);
  //     } else {
  //       throw Exception('Failed to load shop list');
  //     }
  //   } catch (error) {
  //     throw Exception('Failed to load shop list');
  //   }
  // }

  Future<ShopModel> get_product_shops() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/product_shops'),
        headers: {'Content-Type': 'application/json'},
      );
      print('Shop API response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ShopModel.fromJson(data);
      } else {
        throw Exception('Failed to load shop list');
      }
    } catch (error) {
      throw Exception('Failed to load shop list');
    }
  }

  ///api for floor list
  Future<FloorModel> get_product_floors([Map<String, dynamic>? params]) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/product_floor'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(params ?? {}),
      );
      print(' Floor API response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return FloorModel.fromJson(data);
      } else {
        throw Exception('Failed to load floor list');
      }
    } catch (error) {
      throw Exception('Failed to load floor list');
    }
  }

//// api for rack list
  Future<RackModel> get_rack_numbers([Map<String, dynamic>? params]) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/product_rack'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(params ?? {}),
      );

      print(' Rack API response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return RackModel.fromJson(data);
      } else {
        throw Exception('Failed to load rack list');
      }
    } catch (error) {
      throw Exception('Failed to load rack list');
    }
  }

  ///api for epc detials screen
  Future<EPCDetailModel?> check_epc_availability({
    required int shopId,
    required int floorId,
    required int rackId,
    required List<String> epcCode,
    //required String epcCode,
  }) async {
    //final uri = Uri.parse('$baseUrl/check_epc');
    final uri = Uri.parse('$baseUrl/api/rack/products_with_epc');

    final body = jsonEncode({
      'shopId': shopId,
      'floorId': floorId,
      'rackId': rackId,
      'epc_code': epcCode,
      //'epc_codes': epcCode,
    });

    try {
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );
      print(' EPC API response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // print('Decoded JSON: ${jsonEncode(data['result'])}');

        if (data['result']['status'] == 'error') {
          throw Exception('Backend Error: ${data['result']['message']}');
        }
        // if (data['status'] == 'error') {
        //   throw Exception('Backend Error: ${data['message']}');
        // }

        return EPCDetailModel.fromJson(data['result']);
        // return EPCDetailModel.fromJson(data);
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (error) {
      rethrow;
    }
  }

  //api for product list
  // Future<List<ProductDetailModel>> fetchProductListByRackId(int rackId) async {
  //   final uri = Uri.parse('$baseUrl/api/rack/products');
  //   final body = jsonEncode({'rackId': rackId});

  //   try {
  //     final response = await http.post(
  //       uri,
  //       headers: {'Content-Type': 'application/json'},
  //       body: body,
  //     );

  //     print('Product List API response: ${response.body}');

  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);

  //       if (data['status'] == 'success') {
  //         List<dynamic> list = data['data'];

  //         return list.map((json) => ProductDetailModel.fromJson(json)).toList();
  //       } else {
  //         throw Exception('Backend Error: ${data['message']}');
  //       }
  //     } else {
  //       throw Exception('HTTP Error: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('Error fetching product list: $e');
  //     rethrow;
  //   }
  // }
}





////get method api
//   ///Api for shop list
//   Future<ShopModel> get_product_shops() async {
//     try {
//       final uri = Uri.parse('$baseUrl/api/product_shops');

//       final response = await http.get(
//         uri,
//         headers: {'Content-Type': 'application/json'},
//       );

//       print('Response status: ${response.statusCode}');
//       print('Response body: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         return ShopModel.fromJson(data);
//       } else {

//         throw Exception('Failed to load shop list');
//       }
//     } catch (error) {
//       print('Error occurred: $error');
//       throw Exception('Failed to load shop list');
//     }
//   }

//   ///api for floor list

//   Future<FloorModel> get_product_floors() async {
//     try {
//       final uri = Uri.parse('$baseUrl/api/product_floor');

//       final response = await http.get(
//         uri,
//         headers: {'Content-Type': 'application/json'},
//       );

//       print('Response status: ${response.statusCode}');
//       print('Response body: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         return FloorModel.fromJson(data);
//       } else {
//         throw Exception('Failed to load floor list');
//       }
//     } catch (error) {
//       print('Error occurred: $error');
//       throw Exception('Failed to load floor list');
//     }
//   }

// //// api for rack list
//   Future<RackModel> get_rack_numbers() async {
//     try {
//       final uri = Uri.parse('$baseUrl/api/product_rack');

//       final response = await http.get(
//         uri,
//         headers: {'Content-Type': 'application/json'},
//       );

//       print('Response status: ${response.statusCode}');
//       print('Response body: ${response.body}');

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         return RackModel.fromJson(data);
//       } else {
//         throw Exception('Failed to load rack list');
//       }
//     } catch (error) {
//       print('Error occurred: $error');
//       throw Exception('Failed to load rack list');
//     }
//   }
