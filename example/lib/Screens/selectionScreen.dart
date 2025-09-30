// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:rfid_c72_plugin_example/API/ApiUtil.dart';
import 'package:rfid_c72_plugin_example/Screens/product_list_screen.dart';
import 'package:rfid_c72_plugin_example/Screens/rfid_details_screen.dart';
import 'package:rfid_c72_plugin_example/Screens/rfid_scanner.dart';

class ShopFloorRackSelectionScreen extends StatefulWidget {
  const ShopFloorRackSelectionScreen({Key? key}) : super(key: key);

  @override
  State<ShopFloorRackSelectionScreen> createState() =>
      _ShopFloorRackSelectionScreenState();
}

class _ShopFloorRackSelectionScreenState
    extends State<ShopFloorRackSelectionScreen> {
  List shops = [];
  List<String> shop_data = [];
  String? _selectedShop;

  List floors = [];
  List<String> floor_data = [];
  String? _selectedFloor;

  List racks = [];
  List<String> rack_data = [];
  String? _selectedRack;

  int? _selectedShopId;
  int? _selectedFloorId;
  int? _selectedRackId;

  void _navigateToScanner() {
    if (_selectedShop != null &&
        _selectedFloor != null &&
        _selectedRack != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RfidScanner(
            shop: _selectedShop!,
            floor: _selectedFloor!,
            rack: _selectedRack!,
            shopId: _selectedShopId!,
            floorId: _selectedFloorId!,
            rackId: _selectedRackId!,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select all fields!'),
          backgroundColor: Color.fromARGB(255, 61, 59, 59),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchshops();
    fetchfloors();
    fetchracks();
  }

  ///shop list
  fetchshops() async {
    try {
      final response = await ApiUtil().get_product_shops();
      if (response.status == 'success' && response.shops.isNotEmpty) {
        shops = response.shops;
        shop_data.clear();
        // for (var element in shops) {
        //   shop_data.add(element.shopLocation);
        for (var element in shops) {
          shop_data.add(element.shopName);
        }
        setState(() {});
        print(shop_data);
      } else {
        print('Failed to fetch shops: ${response.status}');
      }
    } catch (e) {
      print('Error fetching shops: $e');
    }
  }

  ///floor list
  fetchfloors() async {
    if (_selectedShop == null) {
      print('Please select a shop before fetching floors.');
      return;
    }
    try {
      // var selectedShopId = shops
      //     .firstWhere(
      //       (shop) => shop.shopLocation == _selectedShop,
      //     )
      //     .shopId;
      var selectedShopId = shops
          .firstWhere(
            (shop) => shop.shopName == _selectedShop,
          )
          .shopId;

      final response =
          await ApiUtil().get_product_floors({'shopId': selectedShopId});
      if (response.status == 'success' && response.floors.isNotEmpty) {
        floors = response.floors;
        floor_data.clear();
        for (var element in floors) {
          floor_data.add(element.floorNumber);
        }
        setState(() {});
        print(floor_data);
      } else {
        print('Failed to fetch floors: ${response.status}');
      }
    } catch (e) {
      print('Error fetching floors: $e');
    }
  }

////rack list
  fetchracks() async {
    if (_selectedFloor == null) {
      print('Please select a floor before fetching racks.');
      return;
    }
    try {
      var selectedFloorId = floors
          .firstWhere(
            (floor) => floor.floorNumber == _selectedFloor,
          )
          .floorId;
      final response =
          await ApiUtil().get_rack_numbers({'floorId': selectedFloorId});
      if (response.status == 'success' && response.racks.isNotEmpty) {
        racks = response.racks;
        rack_data.clear();
        for (var element in racks) {
          rack_data.add(element.rackNumber);
        }
        setState(() {});
        print(rack_data);
      } else {
        print('Failed to fetch racks: ${response.status}');
      }
    } catch (e) {
      print('Error fetching racks: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Scanner',
          style: TextStyle(fontSize: 22, color: Colors.black),
        ),
        backgroundColor: Colors.blue[400],
        centerTitle: true,
      ),
      body: SingleChildScrollView(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 30),
          SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 50,
              child: DropdownSearch<String>(
                  popupProps: const PopupProps.menu(
                    showSelectedItems: true,
                    menuProps: MenuProps(
                      backgroundColor: Colors.white,
                    ),
                  ),
                  items: shop_data,
                  dropdownDecoratorProps: DropDownDecoratorProps(
                    dropdownSearchDecoration: getInputDecoration(
                        //    'Shop Location', Icons.location_city),
                        'Shop Name',
                        Icons.location_city),
                  ),
                  onChanged: (value) {
                    if (value != null) {
                      //add setState to show fields name in
                      //product details screen also update in floors and rack
                      setState(() {
                        _selectedShop = value;
                      });
                      for (var obj in shops) {
                        // if (obj.shopLocation == value) {
                        //   _selectedShop = obj.shopLocation;
                        if (obj.shopName == value) {
                          _selectedShopId = obj.shopId;
                          _selectedShop = obj.shopName;

                          break;
                        }
                      }
                      print('Selected Shop: $_selectedShop');
                      fetchfloors();
                    }
                  })),
          const SizedBox(height: 5),
          SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 50,
              child: DropdownSearch<String>(
                // enabled: _selectedShop != null,
                popupProps: const PopupProps.menu(
                  showSelectedItems: true,
                  menuProps: MenuProps(
                    backgroundColor: Colors.white,
                  ),
                ),
                items: floor_data,
                dropdownDecoratorProps: DropDownDecoratorProps(
                  dropdownSearchDecoration:
                      getInputDecoration('Floor Number', Icons.home),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedFloor = value;
                    });

                    for (var obj in floors) {
                      if (obj.floorNumber == value) {
                        _selectedFloorId = obj.floorId;
                        _selectedFloor = obj.floorNumber;
                        break;
                      }
                    }
                    print('Selected Floor: $_selectedFloor');
                    fetchracks();
                  }
                },
              )),
          const SizedBox(height: 10),
          SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 50,
              child: DropdownSearch<String>(
                  popupProps: const PopupProps.menu(
                    showSelectedItems: true,
                    menuProps: MenuProps(
                      backgroundColor: Colors.white,
                    ),
                  ),
                  items: rack_data,
                  dropdownDecoratorProps: DropDownDecoratorProps(
                    dropdownSearchDecoration:
                        getInputDecoration('Rack Number', Icons.shelves),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _selectedRack = value;
                    });
                    if (value != null) {
                      for (var obj in racks) {
                        if (obj.rackNumber == value) {
                          _selectedRackId = obj.rackId;
                          _selectedRack = obj.rackNumber;
                          break;
                        }
                      }
                      print('Selected Rack: $_selectedRack');
                    }
                  })),
          const SizedBox(height: 25),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                // shape: RoundedRectangleBorder(
                //   borderRadius: BorderRadius.circular(10),
                // ),
              ),
              onPressed: _navigateToScanner,

              // onPressed: () {
              //   Navigator.of(context).pushReplacement(
              //     MaterialPageRoute(
              //         builder: (_) => RfidScanner(
              //               shop: 'Shree Jewellers',
              //               floor: '1',
              //               rack: '1',
              //             )),
              //   );
              // },

              child: const Text(
                'Next',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
          ),
          const SizedBox(height: 170),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Text(
              "Dreamwarez",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                shadows: [
                  Shadow(
                    blurRadius: 3.0,
                    color: Color.fromARGB(115, 11, 10, 10),
                  ),
                ],
              ),
            ),
          ),
        ],
      )),
    );
  }
}

InputDecoration getInputDecoration(String labelText, IconData icon) {
  return InputDecoration(
    filled: true,
    fillColor: Colors.white,
    labelText: labelText,
    labelStyle: const TextStyle(),
    hintText: '',
    floatingLabelBehavior: FloatingLabelBehavior.never,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(
        color: Colors.black,
        width: 1.0,
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(
        color: Colors.black,
        width: 1.0,
      ),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(
        color: Colors.grey,
        width: 1.0,
      ),
    ),
    prefixIcon: Icon(
      icon,
      color: const Color.fromARGB(255, 3, 29, 76),
    ),
  );
}

////for get method
// fetchfloors() async {
//   try {
//     final response = await ApiUtil().get_product_floors();
//     if (response.status == 'success' && response.floors.isNotEmpty) {
//       floors = response.floors;
//       floor_data.clear();
//       for (var element in floors) {
//         floor_data.add(element.floorNumber);
//       }
//       setState(() {});
//       print(floor_data);
//     } else {
//       print('Failed to fetch floors: ${response.status}');
//     }
//   } catch (e) {
//     print('Error fetching floors: $e');
//   }
// }

///rack list
// fetchracks() async {
//   try {
//     final response = await ApiUtil().get_rack_numbers();
//     if (response.status == 'success' && response.racks.isNotEmpty) {
//       racks = response.racks;
//       rack_data.clear();
//       for (var element in racks) {
//         rack_data.add(element.rackNumber);
//       }
//       setState(() {});
//       print(rack_data);
//     } else {
//       print('Failed to fetch racks: ${response.status}');
//     }
//   } catch (e) {
//     print('Error fetching racks: $e');
//   }
// }
