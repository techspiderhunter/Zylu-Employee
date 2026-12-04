import 'package:flutter/material.dart';

import 'screens/employee_list_screen.dart';

void main() {
  runApp(const ZyluEmployeeApp());
}

class ZyluEmployeeApp extends StatelessWidget {
  const ZyluEmployeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zylu Employee Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const EmployeeListScreen(),
    );
  }
}
