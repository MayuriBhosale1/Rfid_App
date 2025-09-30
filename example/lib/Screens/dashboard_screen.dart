import 'package:flutter/material.dart';
import 'package:rfid_c72_plugin_example/Screens/product_list_screen.dart';
import 'package:rfid_c72_plugin_example/Screens/profile_screen.dart';
import 'package:rfid_c72_plugin_example/Screens/rfid_details_screen.dart';
import 'package:rfid_c72_plugin_example/Screens/rfid_scanner.dart';
import 'package:rfid_c72_plugin_example/Screens/selectionScreen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Widget _buildCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: color.withOpacity(.15)),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: color,
            ),
            const SizedBox(
              height: 12,
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, color: Colors.blueGrey),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // leading: IconButton(
        //   icon: const Icon(
        //     Icons.menu,
        //     color: Colors.black,
        //   ),
        //   tooltip: 'Menu',
        //   onPressed: () {},
        // ),
        title: const Text(
          'Inventory control pannel',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
        ),
        backgroundColor: Colors.blue[400],
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.person,
              color: Colors.black,
            ),
            tooltip: 'Profile',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: .9,
          children: [
            _buildCard(
              title: 'Scanner Setup',
              icon: Icons.qr_code_scanner,
              color: const Color.fromARGB(255, 109, 146, 110),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ShopFloorRackSelectionScreen()),
              ),
            ),
            _buildCard(
              title: 'Product Details',
              icon: Icons.info_outline,
              color: const Color.fromARGB(255, 109, 146, 110),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => RfidDetailScreen(
                          shopId: 1,
                          floorId: 1,
                          rackId: 1,
                          epcs: [],
                          shopName: '',
                          floorNumber: '',
                          rackNumber: '',
                        )),
              ),
            ),
            _buildCard(
              title: 'Scan Results',
              icon: Icons.list_alt,
              color: const Color.fromARGB(255, 109, 146, 110),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const RfidScanner(
                          shop: '',
                          floor: '',
                          rack: '',
                          shopId: 1,
                          floorId: 1,
                          rackId: 1,
                        )),
              ),
            ),
            _buildCard(
              title: 'Product List',
              icon: Icons.list_alt,
              color: const Color.fromARGB(255, 109, 146, 110),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProductListScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
