import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'services/payroll_service.dart'; // ✅ Add payroll service

void main() {
  // Test payroll service (optional - remove if you don't want console output)
  print('🧪 Testing Payroll Service...\n');

  var salaryData = PayrollService.calculateSalary(
    basicSalary: 5000,
    overtimeHours: 5,
    hourlyRate: 50,
  );

  PayrollService.printSalaryDetails(salaryData);

  // Run Flutter app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eWoreda Digital HQ',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginScreen(), // Start directly with login screen
      debugShowCheckedModeBanner: false,
    );
  }
}
