// ignore_for_file: prefer_const_constructors

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:rfid_c72_plugin_example/Screens/dashboard_screen.dart';
import 'package:rfid_c72_plugin_example/Screens/login_screen.dart';
import 'package:rfid_c72_plugin_example/Screens/rfid_details_screen.dart';
import 'package:rfid_c72_plugin_example/Screens/rfid_scanner.dart';
import 'package:rfid_c72_plugin_example/Screens/selectionScreen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Timer(Duration(seconds: 3), () {
    //   Navigator.of(context).pushReplacement(
    //     MaterialPageRoute(builder: (_) => ShopFloorRackSelectionScreen()),
    //   );
    // });

    // Timer(Duration(seconds: 3), () {
    //   Navigator.of(context).pushReplacement(
    //     MaterialPageRoute(builder: (_) => DashboardScreen()),
    //   );
    // });

    Timer(Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/images/dreamwarezlogo.jpg',
          width: 150,
          height: 150,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
