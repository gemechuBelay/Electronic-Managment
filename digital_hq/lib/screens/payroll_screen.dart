import 'package:flutter/material.dart';

class PayrollScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final bool isAdmin;

  const PayrollScreen({
    super.key,
    required this.user,
    required this.isAdmin,
  });

  @override
  State<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends State<PayrollScreen> {
  final List<EmployeePayroll> _employees = [
    EmployeePayroll(
      id: '1',
      name: 'John Doe',
      department: 'Technology',
      baseSalary: 25000,
      allowances: 5000,
      deductions: 2000,
      netSalary: 28000,
      status: 'Paid',
      payDate: DateTime(2024, 1, 25),
    ),
    EmployeePayroll(
      id: '2',
      name: 'Jane Smith',
      department: 'Research',
      baseSalary: 22000,
      allowances: 4000,
      deductions: 1500,
      netSalary: 24500,
      status: 'Pending',
      payDate: DateTime(2024, 1, 25),
    ),
    EmployeePayroll(
      id: '3',
      name: 'Mike Johnson',
      department: 'Finance',
      baseSalary: 28000,
      allowances: 6000,
      deductions: 2500,
      netSalary: 31500,
      status: 'Paid',
      payDate: DateTime(2024, 1, 25),
    ),
  ];

  String _selectedMonth = 'January 2024';
  double _totalPayroll = 0;

  @override
  void initState() {
    super.initState();
    _calculateTotalPayroll();
  }

  void _calculateTotalPayroll() {
    double total = 0;
    for (var employee in _employees) {
      total += employee.netSalary;
    }
    setState(() {
      _totalPayroll = total;
    });
  }

  void _processPayment(String employeeId) {
    setState(() {
      final employee = _employees.firstWhere((emp) => emp.id == employeeId);
      employee.status = 'Paid';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment processed successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _viewPayslip(EmployeePayroll employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Employee Payslip'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: CircleAvatar(
                  backgroundColor: Colors.purple,
                  radius: 30,
                  child: Text(
                    employee.name[0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildPayslipRow('Employee Name', employee.name),
              _buildPayslipRow('Department', employee.department),
              _buildPayslipRow('Base Salary', 'ETB ${employee.baseSalary}'),
              _buildPayslipRow('Allowances', 'ETB ${employee.allowances}'),
              _buildPayslipRow('Deductions', 'ETB ${employee.deductions}'),
              const Divider(),
              _buildPayslipRow(
                'Net Salary',
                'ETB ${employee.netSalary}',
                isBold: true,
                color: Colors.green,
              ),
              _buildPayslipRow('Status', employee.status),
              _buildPayslipRow(
                'Pay Date',
                '${employee.payDate.day}/${employee.payDate.month}/${employee.payDate.year}',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (widget.isAdmin && employee.status == 'Pending')
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _processPayment(employee.id);
              },
              child: const Text('Process Payment'),
            ),
        ],
      ),
    );
  }

  Widget _buildPayslipRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color ?? Colors.black,
              fontSize: isBold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Paid':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payroll System'),
        backgroundColor: Colors.purpleAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // User Info Card
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.purpleAccent,
                    child: Text(
                      widget.user['name'][0],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.user['name'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${widget.user['department']} • ${widget.isAdmin ? 'Admin' : 'Employee'}',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Payroll Summary
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem(
                      'Total Payroll',
                      'ETB ${_totalPayroll.toInt()}',
                      Icons.attach_money,
                      Colors.green),
                  _buildSummaryItem('Employees', '${_employees.length}',
                      Icons.people, Colors.blue),
                  _buildSummaryItem(
                      'Paid',
                      '${_employees.where((e) => e.status == 'Paid').length}',
                      Icons.check_circle,
                      Colors.green),
                  _buildSummaryItem(
                      'Pending',
                      '${_employees.where((e) => e.status == 'Pending').length}',
                      Icons.pending,
                      Colors.orange),
                ],
              ),
            ),
          ),

          // Month Filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text(
                  'Payroll for:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _selectedMonth,
                  items: [
                    'January 2024',
                    'February 2024',
                    'March 2024',
                    'April 2024',
                    'May 2024'
                  ].map((String value) {
                    return DropdownMenuItem(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedMonth = value!;
                    });
                  },
                ),
              ],
            ),
          ),

          // Employees List
          Expanded(
            child: _employees.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.payment, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No Payroll Data',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        Text(
                          'Payroll data will appear here',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _employees.length,
                    itemBuilder: (context, index) {
                      final employee = _employees[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        elevation: 2,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.purpleAccent,
                            child: Text(
                              employee.name[0],
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            employee.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${employee.department} • ETB ${employee.netSalary}'),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(employee.status)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  employee.status,
                                  style: TextStyle(
                                    color: _getStatusColor(employee.status),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          trailing: widget.isAdmin &&
                                  employee.status == 'Pending'
                              ? IconButton(
                                  icon: const Icon(Icons.payment,
                                      color: Colors.green),
                                  onPressed: () => _processPayment(employee.id),
                                  tooltip: 'Process Payment',
                                )
                              : null,
                          onTap: () => _viewPayslip(employee),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
      String title, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

class EmployeePayroll {
  String id;
  String name;
  String department;
  double baseSalary;
  double allowances;
  double deductions;
  double netSalary;
  String status;
  DateTime payDate;

  EmployeePayroll({
    required this.id,
    required this.name,
    required this.department,
    required this.baseSalary,
    required this.allowances,
    required this.deductions,
    required this.netSalary,
    required this.status,
    required this.payDate,
  });
}
