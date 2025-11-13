class PayrollService {
  // Overtime calculation (1.5x normal rate)
  static double calculateOvertime(int hours, double rate) {
    return hours * rate * 1.5;
  }

  // Main salary calculation
  static Map<String, double> calculateSalary({
    double basicSalary = 5000,
    int overtimeHours = 0,
    double hourlyRate = 0,
    double otherDeductions = 0,
  }) {
    double bonus = 150;
    double allowances = 6000;
    double tax = basicSalary * 0.10; // 10% tax
    double pension = basicSalary * 0.07; // 7% pension
    double overtimeAmount = calculateOvertime(overtimeHours, hourlyRate);

    // Total calculations
    double totalEarnings = basicSalary + bonus + allowances + overtimeAmount;
    double totalDeductions = tax + pension + otherDeductions;
    double netSalary = totalEarnings - totalDeductions;

    // Return all data
    return {
      'basicSalary': basicSalary,
      'bonus': bonus,
      'allowances': allowances,
      'overtimeAmount': overtimeAmount,
      'totalEarnings': totalEarnings,
      'tax': tax,
      'pension': pension,
      'otherDeductions': otherDeductions,
      'totalDeductions': totalDeductions,
      'netSalary': netSalary,
    };
  }

  // SMS generation for employer
  static String generateSMS(Map<String, double> salaryData) {
    double additions = salaryData['bonus']! +
        salaryData['allowances']! +
        salaryData['overtimeAmount']!;

    return '''
💰 Payroll Alert
Basic: ${salaryData['basicSalary']?.toStringAsFixed(2)} Birr
Additions: ${additions.toStringAsFixed(2)} Birr
Deductions: ${salaryData['totalDeductions']?.toStringAsFixed(2)} Birr
Net Salary: ${salaryData['netSalary']?.toStringAsFixed(2)} Birr
Paid on: ${DateTime.now().toString().substring(0, 10)}
Thank you! 🎉
    ''';
  }

  // Print detailed results (for testing)
  static void printSalaryDetails(Map<String, double> salaryData) {
    print('💰 Salary Calculation Results:');
    print('=' * 40);
    salaryData.forEach((key, value) {
      print('${key}: ${value.toStringAsFixed(2)} Birr');
    });
    print('=' * 40);

    String sms = generateSMS(salaryData);
    print('📱 SMS Message:');
    print(sms);
  }
}
