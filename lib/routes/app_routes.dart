import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/add_medicine_screen.dart';
import '../screens/edit_medicine_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String add = '/add';
  static const String edit = '/edit';

  static Map<String, WidgetBuilder> routes = {
    home: (context) => HomeScreen(),
    add: (context) => AddMedicineScreen(),
    edit: (context) => EditMedicineScreen(),
  };
}