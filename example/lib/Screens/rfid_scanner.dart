//ignore_for_file: prefer_final_fields, avoid_unnecessary_containers
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rfid_c72_plugin/rfid_c72_plugin.dart';
import 'package:rfid_c72_plugin/tag_epc.dart';
import 'package:rfid_c72_plugin_example/Screens/rfid_details_screen.dart';

class RfidScanner extends StatefulWidget {
  final String shop;
  final String floor;
  final String rack;

  final int shopId;
  final int floorId;
  final int rackId;

  const RfidScanner({
    Key? key,
    required this.shop,
    required this.floor,
    required this.rack,
    required this.shopId,
    required this.floorId,
    required this.rackId,
  }) : super(key: key);

  @override
  State<RfidScanner> createState() => _RfidScannerState();
}

class _RfidScannerState extends State<RfidScanner> {
  String _platformVersion = 'Unknown';
  bool _isShopSelected = false;
  bool _isConnected = false;
  bool _isLoading = true;
  bool _isContinuousCall = false;
  int _totalEPC = 0;
  List<TagEpc> _data = [];
  List<String> scannedEPCs = [];

  String? _selectedShop;
  String? _selectedFloor;
  String? _selectedRack;

  List shops = [];
  List floors = [];
  List racks = [];
  int? _selectedShopId;
  int? _selectedFloorId;
  int? _selectedRackId;

  @override
  void initState() {
    //assign these values from widget to local variable
    _selectedShop = widget.shop;
    _selectedFloor = widget.floor;
    _selectedRack = widget.rack;

    _selectedShopId = widget.shopId;
    _selectedFloorId = widget.floorId;
    _selectedRackId = widget.rackId;

    for (var shop in shops) {
      if (shop.shopLocation == _selectedShop) {
        _selectedShopId = shop.shopId;
        break;
      }
    }

    for (var shop in floors) {
      if (shop.shopLocation == _selectedShop) {
        _selectedFloorId = shop.floorId;
        break;
      }
    }
    for (var shop in racks) {
      if (shop.shopLocation == _selectedShop) {
        _selectedRackId = shop.rackId;
        break;
      }
    }

    super.initState();
    initPlatformState();
  }

  @override
  void dispose() {
    super.dispose();
    closeAll();
  }

  closeAll() {
    RfidC72Plugin.stopScan;
    RfidC72Plugin.close;
  }

  Future<void> initPlatformState() async {
    String platformVersion;
    try {
      platformVersion = (await RfidC72Plugin.platformVersion)!;
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }
    RfidC72Plugin.connectedStatusStream
        .receiveBroadcastStream()
        .listen(updateIsConnected);
    RfidC72Plugin.tagsStatusStream.receiveBroadcastStream().listen(updateTags);
    await RfidC72Plugin.connect;
    await RfidC72Plugin.connectBarcode;

    if (!mounted) return;

    setState(() {
      _platformVersion = platformVersion;
      _isLoading = false;
    });
  }

  void updateTags(dynamic result) async {
    setState(() {
      _data = TagEpc.parseTags(result);
      _totalEPC = _data.toSet().toList().length;
      scannedEPCs =
          _data.map((tag) => tag.epc.replaceAll(RegExp('EPC:'), '')).toList();
    });
  }

  void updateIsConnected(dynamic isConnected) {
    setState(() {
      _isConnected = isConnected;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: true,
          title: const Text(
            'Scanner',
            style: TextStyle(fontSize: 22, color: Colors.black),
          ),
          backgroundColor: Colors.blue[400],
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(height: 30),
            SizedBox(
              width: 250,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(29.0),
                  ),
                ),
                child: const Text(
                  'Start Single Reading',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () async {
                  await RfidC72Plugin.startSingle;
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 250,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isContinuousCall ? Colors.red : Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(29.0),
                  ),
                ),
                child: _isContinuousCall
                    ? const Text(
                        'Stop Continuous Reading',
                        style: TextStyle(color: Colors.white),
                      )
                    : const Text(
                        'Start Continuous Reading',
                        style: TextStyle(color: Colors.white),
                      ),
                onPressed: () async {
                  bool? isStarted = _isContinuousCall == true
                      ? await RfidC72Plugin.stop
                      : await RfidC72Plugin.startContinuous;
                  setState(() {
                    _isContinuousCall = !_isContinuousCall;
                  });
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 250,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(29.0),
                  ),
                ),
                child: const Text(
                  'Clear Data',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () async {
                  await RfidC72Plugin.clearData;
                  setState(() {
                    _data.clear();
                    scannedEPCs.clear();
                  });
                },
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 250,
              height: 40,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(29.0),
                  ),
                ),
                child: const Text(
                  'View All Details',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () {
                  print('EPCs: $scannedEPCs');
                  print('Shop: $_selectedShop');
                  print('Floor: $_selectedFloor');
                  print('Rack: $_selectedRack');

                  // print('Shop: $_selectedShop (${_selectedShopId})');
                  // print('Floor: $_selectedFloor (${_selectedFloorId})');
                  // print('Rack: $_selectedRack (${_selectedRackId})');

                  if (scannedEPCs.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please scan at least one EPC code'),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RfidDetailScreen(
                        epcs: scannedEPCs,
                        shopId: _selectedShopId ?? 0,
                        floorId: _selectedFloorId ?? 0,
                        rackId: _selectedRackId ?? 0,

                        // shopId: 1, // if using dummy, else pass actual id
                        // floorId: 1,
                        // rackId: 1,
                        shopName: _selectedShop!,
                        floorNumber: _selectedFloor!,
                        rackNumber: _selectedRack!,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: MediaQuery.of(context).size.width,
              height: 50,
              color: Colors.blue[400],
              child: Center(
                child: Text(
                  'Total EPC: $_totalEPC',
                ),
              ),
            ),
            ..._data.map(
              (TagEpc tag) {
                return Card(
                  color: Colors.blue.shade50,
                  child: Container(
                    width: 330,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      'Tag: ${tag.epc.replaceAll(RegExp('EPC:'), '')}',
                      style: TextStyle(color: Colors.blue.shade800),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 170),
          ]),
        ));
  }
}

// //ignore_for_file: prefer_final_fields, avoid_unnecessary_containers
// import 'package:dropdown_search/dropdown_search.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:rfid_c72_plugin/rfid_c72_plugin.dart';
// import 'package:rfid_c72_plugin/tag_epc.dart';
// import 'package:rfid_c72_plugin_example/API/ApiUtil.dart';
// import 'package:rfid_c72_plugin_example/rfid_details_screen.dart';

// class RfidScanner extends StatefulWidget {
//   const RfidScanner({Key? key}) : super(key: key);

//   @override
//   State<RfidScanner> createState() => _RfidScannerState();
// }

// class _RfidScannerState extends State<RfidScanner> {
//   String _platformVersion = 'Unknown';
//   bool _isShopSelected = false;
//   bool _isConnected = false;
//   bool _isLoading = true;
//   bool _isContinuousCall = false;
//   int _totalEPC = 0;
//   List<TagEpc> _data = [];
//   List<String> scannedEPCs = [];

//   List shops = [];
//   List<String> shop_data = [];
//   String? _selectedShop;

//   List floors = [];
//   List<String> floor_data = [];
//   String? _selectedFloor;

//   List racks = [];
//   List<String> rack_data = [];
//   String? _selectedRack;

//   @override
//   void initState() {
//     super.initState();
//     initPlatformState();
//     fetchshops();
//     fetchfloors();
//     fetchracks();
//   }

//   ///shop list
//   fetchshops() async {
//     try {
//       final response = await ApiUtil().get_product_shops();
//       if (response.status == 'success' && response.shops.isNotEmpty) {
//         shops = response.shops;
//         shop_data.clear();
//         for (var element in shops) {
//           shop_data.add(element.shopLocation);
//         }
//         setState(() {});
//         print(shop_data);
//       } else {
//         print('Failed to fetch shops: ${response.status}');
//       }
//     } catch (e) {
//       print('Error fetching shops: $e');
//     }
//   }

//   ///floor list
//   fetchfloors() async {
//     try {
//       final response = await ApiUtil().get_product_floors();
//       if (response.status == 'success' && response.floors.isNotEmpty) {
//         floors = response.floors;
//         floor_data.clear();
//         for (var element in floors) {
//           floor_data.add(element.floorNumber);
//         }
//         setState(() {});
//         print(floor_data);
//       } else {
//         print('Failed to fetch floors: ${response.status}');
//       }
//     } catch (e) {
//       print('Error fetching floors: $e');
//     }
//   }

// ////rack list
//   fetchracks() async {
//     try {
//       final response = await ApiUtil().get_rack_numbers();
//       if (response.status == 'success' && response.racks.isNotEmpty) {
//         racks = response.racks;
//         rack_data.clear();
//         for (var element in racks) {
//           rack_data.add(element.rackNumber);
//         }
//         setState(() {});
//         print(rack_data);
//       } else {
//         print('Failed to fetch racks: ${response.status}');
//       }
//     } catch (e) {
//       print('Error fetching racks: $e');
//     }
//   }

//   @override
//   void dispose() {
//     super.dispose();
//     closeAll();
//   }

//   closeAll() {
//     RfidC72Plugin.stopScan;
//     RfidC72Plugin.close;
//   }

//   Future<void> initPlatformState() async {
//     String platformVersion;
//     try {
//       platformVersion = (await RfidC72Plugin.platformVersion)!;
//     } on PlatformException {
//       platformVersion = 'Failed to get platform version.';
//     }
//     RfidC72Plugin.connectedStatusStream
//         .receiveBroadcastStream()
//         .listen(updateIsConnected);
//     RfidC72Plugin.tagsStatusStream.receiveBroadcastStream().listen(updateTags);
//     await RfidC72Plugin.connect;
//     await RfidC72Plugin.connectBarcode;

//     if (!mounted) return;

//     setState(() {
//       _platformVersion = platformVersion;
//       _isLoading = false;
//     });
//   }

//   void updateTags(dynamic result) async {
//     setState(() {
//       _data = TagEpc.parseTags(result);
//       _totalEPC = _data.toSet().toList().length;
//       scannedEPCs =
//           _data.map((tag) => tag.epc.replaceAll(RegExp('EPC:'), '')).toList();
//     });
//   }

//   void updateIsConnected(dynamic isConnected) {
//     setState(() {
//       _isConnected = isConnected;
//     });
//   }

//   InputDecoration getInputDecoration(String labelText, IconData icon) {
//     return InputDecoration(
//       filled: true,
//       fillColor: Colors.white,
//       labelText: labelText,
//       labelStyle: TextStyle(),
//       hintText: '',
//       floatingLabelBehavior: FloatingLabelBehavior.never,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(
//           color: Colors.black,
//           width: 1.0,
//         ),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(
//           color: Colors.black,
//           width: 1.0,
//         ),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(
//           color: Colors.grey,
//           width: 1.0,
//         ),
//       ),
//       prefixIcon: Icon(
//         icon,
//         color: const Color.fromARGB(255, 3, 29, 76),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         title: const Text(
//           'Scanner',
//           style: TextStyle(fontSize: 22, color: Colors.black),
//         ),
//         backgroundColor: Colors.blue[400],
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//            SizedBox(height: 30),
//             // Padding(
//             //   padding: const EdgeInsets.symmetric(vertical: 5.0),
//             //   child:
//             SizedBox(
//                   width: 180,
//                   height: 50,
//                   child: DropdownSearch<String>(
//                       popupProps: const PopupProps.menu(
//                         showSelectedItems: true,
//                         menuProps: MenuProps(
//                           backgroundColor: Colors.white,
//                         ),
//                       ),
//                       items: shop_data,
//                       dropdownDecoratorProps: DropDownDecoratorProps(
//                         dropdownSearchDecoration: getInputDecoration(
//                             'Shop Location', Icons.location_city),
//                       ),
//                       onChanged: (value) {
//                         if (value != null) {
//                           for (var obj in shops) {
//                             print(obj.shopLocation);
//                             if (obj.shopName == value) {
//                               _selectedShop = obj.shopLocation;
//                               break;
//                             }
//                           }
//                         }
//                       })),
//            // ),
//                         const SizedBox(height: 5),

//             SizedBox(
//                 width: 180,
//                 height: 50,
//                 child: DropdownSearch<String>(
//                     popupProps: const PopupProps.menu(
//                       showSelectedItems: true,
//                       menuProps: MenuProps(
//                         backgroundColor: Colors.white,
//                       ),
//                     ),
//                     items: floor_data,
//                     dropdownDecoratorProps: DropDownDecoratorProps(
//                       dropdownSearchDecoration:
//                           getInputDecoration('Floor Number', Icons.home),
//                     ),
//                     onChanged: (value) {
//                       if (value != null) {
//                         for (var obj in floors) {
//                           print(obj.floorNumber);
//                           if (obj.floorNumber == value) {
//                             _selectedFloor = obj.floorNumber;
//                             break;
//                           }
//                         }
//                       }
//                     })),
//             const SizedBox(height: 10),

//             SizedBox(
//                 width: 180,
//                 height: 50,
//                 child: DropdownSearch<String>(
//                     popupProps: const PopupProps.menu(
//                       showSelectedItems: true,
//                       menuProps: MenuProps(
//                         backgroundColor: Colors.white,
//                       ),
//                     ),
//                     items: rack_data,
//                     dropdownDecoratorProps: DropDownDecoratorProps(
//                       dropdownSearchDecoration:
//                           getInputDecoration('Rack Number', Icons.shelves),
//                     ),
//                     onChanged: (value) {
//                       if (value != null) {
//                         for (var obj in racks) {
//                           print(obj.rackNumber);
//                           if (obj.rackNumber == value) {
//                             _selectedRack = obj.rackNumber;
//                             break;
//                           }
//                         }
//                       }
//                     })),

//             //   if (_isShopSelected) ...[
//             const SizedBox(height: 10),
//             SizedBox(
//               width: 250,
//               height: 40,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(29.0),
//                   ),
//                 ),
//                 child: const Text(
//                   'Start Single Reading',
//                   style: TextStyle(color: Colors.white),
//                 ),
//                 onPressed: () async {
//                   await RfidC72Plugin.startSingle;
//                 },
//               ),
//             ),
//             const SizedBox(height: 10),
//             SizedBox(
//               width: 250,
//               height: 40,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor:
//                       _isContinuousCall ? Colors.red : Colors.green,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(29.0),
//                   ),
//                 ),
//                 child: _isContinuousCall
//                     ? const Text(
//                         'Stop Continuous Reading',
//                         style: TextStyle(color: Colors.white),
//                       )
//                     : const Text(
//                         'Start Continuous Reading',
//                         style: TextStyle(color: Colors.white),
//                       ),
//                 onPressed: () async {
//                   bool? isStarted = _isContinuousCall == true
//                       ? await RfidC72Plugin.stop
//                       : await RfidC72Plugin.startContinuous;
//                   setState(() {
//                     _isContinuousCall = !_isContinuousCall;
//                   });
//                 },
//               ),
//             ),
//             const SizedBox(height: 10),
//             SizedBox(
//               width: 250,
//               height: 40,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.blueAccent,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(29.0),
//                   ),
//                 ),
//                 child: const Text(
//                   'Clear Data',
//                   style: TextStyle(color: Colors.white),
//                 ),
//                 onPressed: () async {
//                   await RfidC72Plugin.clearData;
//                   setState(() {
//                     _data.clear();
//                     scannedEPCs.clear();
//                   });
//                 },
//               ),
//             ),
//             //  ],
//             const SizedBox(height: 10),

//             SizedBox(
//               width: 250,
//               height: 40,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.blueAccent,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(29.0),
//                   ),
//                 ),
//                 child: const Text(
//                   'View All Details',
//                   style: TextStyle(color: Colors.white),
//                 ),
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => RfidDetailScreen(
//                         epcs: scannedEPCs, shopId: 0, floorId: 0, rackId: 0,
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             const SizedBox(height: 10),
//             Container(
//               width: MediaQuery.of(context).size.width,
//               height: 50,
//               color: Colors.blue[400],
//               child: Center(
//                 child: Text(
//                   'Total EPC: $_totalEPC',
//                   // style: GoogleFonts.lato(
//                   //   color: Colors.black,
//                   //   fontSize: 22,
//                   //  ),
//                 ),
//               ),
//             ),
//             ..._data.map(
//               (TagEpc tag) {
//                 return Card(
//                   color: Colors.blue.shade50,
//                   child: Container(
//                     width: 330,
//                     alignment: Alignment.center,
//                     padding: const EdgeInsets.all(8.0),
//                     child: Text(
//                       'Tag: ${tag.epc.replaceAll(RegExp('EPC:'), '')}',
//                       style: TextStyle(color: Colors.blue.shade800),
//                     ),
//                   ),
//                 );
//               },
//             ),

//             const SizedBox(height: 170),
//             const Padding(
//               padding: EdgeInsets.symmetric(vertical: 16.0),
//               child: Text(
//                 'Dreamwarez',
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Colors.grey,
//                   shadows: [
//                     Shadow(
//                       blurRadius: 3.0,
//                       color: Color.fromARGB(115, 11, 10, 10),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
