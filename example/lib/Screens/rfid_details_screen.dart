import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:rfid_c72_plugin_example/API/ApiUtil.dart';
import 'package:rfid_c72_plugin_example/Model/epcmodel.dart';
import 'package:rfid_c72_plugin_example/Model/productmodel.dart';
import 'package:rfid_c72_plugin_example/Model/epccheckmodel.dart';

class RfidDetailScreen extends StatefulWidget {
  final int shopId;
  final int floorId;
  final int rackId;
  final List<String> epcs;

//Add values to show names
  final String shopName;
  final String floorNumber;
  final String rackNumber;

  const RfidDetailScreen({
    super.key,
    required this.shopId,
    required this.floorId,
    required this.rackId,
    required this.epcs,
    required this.shopName,
    required this.floorNumber,
    required this.rackNumber,
  });

  State<RfidDetailScreen> createState() => _RfidDetailScreenState();
}

class _RfidDetailScreenState extends State<RfidDetailScreen> {
  //Scanned count of epc code
  Map<String, int> scannedCounts = {};
  void handleEpcScan(String epcCode) {
    setState(() {
      scannedCounts[epcCode] = (scannedCounts[epcCode] ?? 0) + 1;
    });
  }

  EPCDetailModel? epcDetail;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadEpcDetail();
  }

  // bool isLoadingProducts = false;

  // @override
  // void initState() {
  //   super.initState();
  //   print("EPC List: ${widget.epcs}");
  //     loadEpcDetail();
  // }

  // void loadEpcDetail() async {
  //   final result = await ApiUtil().check_epc_availability(
  //     shopId: widget.shopId,
  //     floorId: widget.floorId,
  //     rackId: widget.rackId,
  //     epcCode: widget.epcs,
  //    // epcCode: widget.epcs.isNotEmpty ? widget.epcs.first : "",
  //   );

  //   setState(() {
  //     epcDetail = result;
  //     isLoading = false;
  //   });
  // }

  void loadEpcDetail() async {
    try {
      setState(() {
        isLoading = true;
      });

      final result = await ApiUtil().check_epc_availability(
        shopId: widget.shopId,
        floorId: widget.floorId,
        rackId: widget.rackId,
        epcCode: widget.epcs,
      );

      setState(() {
        epcDetail = result;
        isLoading = false;
      });
    } catch (e) {
      print(' Error in loadEpcDetail: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

//Method product list
  // void loadProductList() async {
  //   setState(() {
  //     isLoadingProducts = true;
  //   });

  //   try {
  //     final result = await ApiUtil().fetchProductListByRackId(widget.rackId);
  //     setState(() {
  //       productList = result;
  //     });
  //     print("Loaded products for rack ID: ${widget.rackId}");
  //   } catch (e) {
  //     print("Error fetching products: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("Failed to load product details")),
  //     );
  //   } finally {
  //     setState(() {
  //       isLoadingProducts = false;
  //     });
  //   }
  // }

//===========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: const Text(
          'Product Details',
          style: TextStyle(fontSize: 22, color: Colors.black),
        ),
        backgroundColor: Colors.blue[400],
        centerTitle: true,
      ),

      // body: FutureBuilder<EPCDetailModel?>(
      //   future: ApiUtil().check_epc_availability(
      //       shopId: widget.shopId,
      //       floorId: widget.floorId,
      //       rackId: widget.rackId,
      //       epcCode: widget.epcs),
      //   builder: (context, snapshot) {
      //     if (snapshot.connectionState == ConnectionState.waiting) {
      //       return const Center(child: CircularProgressIndicator());
      //     } else if (snapshot.hasError) {
      //       return const Center(
      //           child: Text('Scan Product to check availability!'));
      //     } else if (!snapshot.hasData || snapshot.data == null) {
      //       return const Center(child: Text('No EPC data found.'));
      //     } else {
      //       final epcDetail = snapshot.data!;
      //       return _buildDetailsView(epcDetail);
      //     }
      //   },
      // ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : epcDetail == null
              ? const Center(child: Text('No EPC data found.'))
              : _buildDetailsView(epcDetail!),
    );
  }

  Widget _buildDetailsView(EPCDetailModel epcDetail) {
    final int totalCount = epcDetail!.products
        .fold(0, (sum, product) => sum + (product.count ?? 0));

    final int availableCount = (epcDetail?.epc_check ?? [])
        .where((e) => e.available == true)
        .fold(0, (sum, e) => sum + (e.quantity ?? 0));

    final int missingCount = totalCount - availableCount;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Shop Name: ${widget.shopName}',
                    //'Shop Name: ${epcDetail.shopName}',

                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text('Floor Number: ${widget.floorNumber}',
                    //'Floor Number: ${epcDetail.floorNumber}',

                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(
                    //'Rack Number: ${epcDetail.rackNumber}',
                    'Rack Number: ${widget.rackNumber}',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 16, //40
                horizontalMargin: 8, //10
                dataRowHeight: 40,
                headingRowHeight: 40,
                headingRowColor: WidgetStateProperty.all(
                  Colors.blue.shade200,
                ),
                columns: const [
                  DataColumn(
                    label: Text(
                      'Product Name',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Product Code',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Total Quantity',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Scanned Quantity',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'Availability',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                ],
                // rows: (epcDetail.products ?? []).map((product) {
                //   final allEpcChecks = epcDetail.epc_check ?? [];
                //   final matchingEpcs = allEpcChecks
                //       .where((check) =>
                //           check.productName == product.product_name &&
                //           check.available)
                //       .toList();
                //   final scannedQty = matchingEpcs.fold<int>(
                //       0, (sum, item) => sum + (item.quantity ?? 1));

                //   final firstMatchingEpc = matchingEpcs.isNotEmpty
                //       ? matchingEpcs.first.epcCode
                //       : 'N/A';
                //   final isAvailable = scannedQty > 0;

                //   return DataRow(
                //     cells: [
                //       DataCell(Text(product.product_name,
                //           style: TextStyle(fontSize: 12))),

                //       DataCell(Container(
                //         color:
                //             isAvailable ? Colors.green[100] : Colors.red[100],
                //         padding: const EdgeInsets.all(6),
                //         width: 200,
                //         child: Text(
                //           firstMatchingEpc,
                //           style: const TextStyle(fontSize: 12),
                //           overflow: TextOverflow.ellipsis,
                //           maxLines: 1,
                //         ),
                //       )),
                //       DataCell(Text('${product.count}',
                //           style: const TextStyle(fontSize: 12))),
                //       DataCell(Text('$scannedQty',
                //           style: const TextStyle(fontSize: 12))),
                //       // DataCell(Text('${product.quantity}',
                //       //     style: const TextStyle(fontSize: 12))),

                //       DataCell(Text(
                //         isAvailable ? 'Yes' : 'No',
                //         style: TextStyle(
                //           color: isAvailable ? Colors.green : Colors.red,
                //           fontSize: 12,
                //         ),
                //       )),
                //     ],
                //   );
                // }).toList(),
                //====================>
                // rows: (epcDetail.products ?? []).map((product) {
                //   final allEpcChecks = epcDetail.epc_check ?? [];

                //   final matchingEpcs = allEpcChecks
                //       .where((check) =>
                //           check.productName == product.product_name &&
                //           check.available)
                //       .toList();

                //   final scannedQty = matchingEpcs.fold<int>(
                //     0,
                //     (sum, item) => sum + (item.quantity ?? 1),
                //   );

                //   final firstMatchingEpc = matchingEpcs.isNotEmpty
                //       ? matchingEpcs.first.epcCode
                //       : 'N/A';

                //   final isAvailable = scannedQty > 0;
                //==============================

                rows: (epcDetail.products ?? []).map((product) {
                  final matchingEpcs = (epcDetail.epc_check ?? [])
                      .where((check) =>
                          check.productName == product.product_name &&
                          check.available)
                      .toList();
                  //Real Time scanned quantity logic
                  final scannedQty = matchingEpcs.length;

                  // final scannedQty = (epcDetail.epc_check ?? [])
                  //     .where((check) =>
                  //         check.productName == product.product_name &&
                  //         check.available == true)
                  //     .fold<int>(0, (sum, item) => sum + (item.quantity ?? 0));

                  // final scannedQty =
                  //     (epcDetail.epc_check as List<EpcCheckModel>? ?? [])
                  //         .where((check) =>
                  //             check.available == true &&
                  //             product.epc_code.contains(check.epcCode))
                  //         .length;

                  final firstMatchingEpc = matchingEpcs.isNotEmpty
                      ? matchingEpcs.first.epcCode
                      : 'N/A';

                  final isAvailable = scannedQty > 0;

                  return DataRow(
                    cells: [
                      DataCell(Text(product.product_name,
                          style: TextStyle(fontSize: 12))),
                      DataCell(Container(
                        color:
                            isAvailable ? Colors.green[100] : Colors.red[100],
                        padding: const EdgeInsets.all(6),
                        width: 200,
                        child: Text(
                          firstMatchingEpc,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      )),
                      DataCell(Text('${product.count}', //
                          style: const TextStyle(fontSize: 12))),
                      DataCell(Text('$scannedQty', //
                          style: const TextStyle(fontSize: 12))),
                      DataCell(Text(
                        isAvailable ? 'Yes' : 'No',
                        style: TextStyle(
                          color: isAvailable ? Colors.green : Colors.red,
                          fontSize: 12,
                        ),
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                // 'Total Count: ${epcDetail.totalCount}',
                'Total Count: $totalCount',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),
              const SizedBox(width: 3),
              Text(
                //  'Available Count: ${epcDetail.availableCount}',
                'Available Count: $availableCount',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.green),
              ),
              const SizedBox(width: 3),
              Text(
                // 'Missing Count: ${epcDetail.missingCount}',
                'Missing Count:$missingCount',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
