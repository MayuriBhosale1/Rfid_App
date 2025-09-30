import 'package:flutter/material.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  //data
  final List<Map<String, dynamic>> _allProducts = [
    {
      'name': 'Gold Ring',
      'category': 'Ring',
      'rfid': '43AF21',
      'price': 25000,
    },
    {
      'name': 'Diamond Necklace',
      'category': 'Necklace',
      'rfid': '98JK21',
      'price': 125000,
    },
    {
      'name': 'Gold Chain',
      'category': 'Chain',
      'rfid': '33BT92',
      'price': 45000,
    },
  ];

  //search and filter state
  String _search = '';
  String? _filterName;
  String? _filterCategory;
  RangeValues _filterPriceRange = const RangeValues(0, 200000);

  @override
  Widget build(BuildContext context) {
    // Apply filters
    final visible = _allProducts.where((p) {
      final name = (p['name'] ?? '') as String;
      final category = (p['category'] ?? '') as String;
      final rfid = (p['rfid'] ?? '') as String;
      final price = (p['price'] ?? 0) as int;

      final okName = _filterName == null ||
          name.toLowerCase().contains(_filterName!.toLowerCase());

      final okCategory = _filterCategory == null || category == _filterCategory;

      final okPrice =
          price >= _filterPriceRange.start && price <= _filterPriceRange.end;

      final okSearch = _search.isEmpty ||
          name.toLowerCase().contains(_search.toLowerCase()) ||
          rfid.toLowerCase().contains(_search.toLowerCase());

      return okName && okCategory && okPrice && okSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        centerTitle: true,
        backgroundColor: Colors.blue[400],
        title: const Text(
          'Product List',
          style: TextStyle(
            fontSize: 22,
            color: Colors.black,
            // fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            //search bar and filter button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      filled: true,
                      hintText: 'Search...',
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.filter_list),
                  label: const Text(
                    'Filter',
                  ),
                  onPressed: _showFilterDialog,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),

            //product table with horizontally scrollable
            Expanded(
              child: SingleChildScrollView(
                child: SingleChildScrollView(
                  //scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 16,
                    headingRowColor: MaterialStatePropertyAll(
                      Theme.of(context).colorScheme.primary.withOpacity(.1),
                    ),
                    columns: const [
                      DataColumn(label: Text('Product')),
                      DataColumn(label: Text('Category')),
                      DataColumn(label: Text('RFID')),
                      DataColumn(label: Text('Price')),
                    ],
                    rows: visible.map((p) {
                      return DataRow(cells: [
                        DataCell(Text(p['name'].toString())),
                        DataCell(Text(p['category'].toString())),
                        DataCell(Text(p['rfid'].toString())),
                        DataCell(Text('Rs. ${p['price']}')),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

//filter
  void _showFilterDialog() {
    String? tempName = _filterName;
    String? tempCategory = _filterCategory;
    RangeValues tempRange = _filterPriceRange;
    bool showSlider = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final size = MediaQuery.of(ctx).size;
        return Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: StatefulBuilder(
            builder: (ctx, setLocalState) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Filter Products',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 1. Category Dropdown
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: 'Category',
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 2,
                            ),
                          ),
                        ),
                        value: tempCategory,
                        items: const [
                          DropdownMenuItem(value: 'Ring', child: Text('Ring')),
                          DropdownMenuItem(
                              value: 'Necklace', child: Text('Necklace')),
                          DropdownMenuItem(
                              value: 'Chain', child: Text('Chain')),
                        ],
                        onChanged: (v) => tempCategory = v,
                      ),
                      const SizedBox(height: 16),

                      //  2. Product Name
                      TextField(
                        decoration: InputDecoration(
                          labelText: 'Product Name',
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 2,
                            ),
                          ),
                        ),
                        controller: TextEditingController(text: tempName),
                        onChanged: (v) => tempName = v.isEmpty ? null : v,
                      ),
                      const SizedBox(height: 16),

                      // 3. Price Range Header
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Price Range: Rs. ${tempRange.start.round()} – Rs. ${tempRange.end.round()}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        trailing: Icon(
                          showSlider
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                        ),
                        onTap: () =>
                            setLocalState(() => showSlider = !showSlider),
                      ),

                      // 4. RangeSlider if toggled
                      if (showSlider)
                        RangeSlider(
                          values: tempRange,
                          min: 0,
                          max: 200000,
                          divisions: 20,
                          labels: RangeLabels(
                            'Rs${tempRange.start.round()}',
                            'Rs${tempRange.end.round()}',
                          ),
                          onChanged: (v) => setLocalState(() => tempRange = v),
                        ),

                      const SizedBox(height: 12),

                      // 5. Action Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _filterName = null;
                                _filterCategory = null;
                                _filterPriceRange =
                                    const RangeValues(0, 200000);
                              });
                              Navigator.pop(ctx);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              textStyle: TextStyle(fontWeight: FontWeight.bold),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                                side: const BorderSide(color: Colors.black),
                              ),
                            ),
                            child: const Text('Clear'),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _filterName = tempName;
                                _filterCategory = tempCategory;
                                _filterPriceRange = tempRange;
                              });
                              Navigator.pop(ctx);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              textStyle: TextStyle(fontWeight: FontWeight.bold),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: const Text('Apply'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
