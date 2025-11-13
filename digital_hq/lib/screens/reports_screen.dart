import 'package:flutter/material.dart';

class ReportsScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final bool isAdmin;

  const ReportsScreen({
    super.key,
    required this.user,
    required this.isAdmin,
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTimeRange = 'This Month';
  String _selectedDepartment = 'All Departments';

  // Mock data for reports
  final Map<String, dynamic> _reportData = {
    'attendance': {
      'totalEmployees': 24,
      'presentToday': 18,
      'onLeave': 4,
      'absent': 2,
      'lateArrivals': 3,
      'dailyTrend': [18, 20, 22, 19, 21, 23, 17],
    },
    'employees': {
      'byDepartment': {
        'Technology': 8,
        'Research': 5,
        'Administration': 4,
        'Finance': 3,
        'Human Resources': 2,
        'Marketing': 2,
      },
      'byGender': {'Male': 14, 'Female': 10},
      'newHires': 3,
    },
    'leave': {
      'approved': 12,
      'pending': 3,
      'rejected': 1,
      'byType': {
        'Annual Leave': 8,
        'Sick Leave': 4,
        'Emergency Leave': 2,
        'Maternity Leave': 1,
        'Paternity Leave': 1,
      },
    },
    'payroll': {
      'totalSalary': 450000,
      'averageSalary': 18750,
      'departmentCosts': {
        'Technology': 160000,
        'Research': 100000,
        'Administration': 80000,
        'Finance': 60000,
        'Human Resources': 30000,
        'Marketing': 20000,
      },
    },
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _exportReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report exported successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _generateCustomReport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Custom Report'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: 'Attendance',
              items: const [
                DropdownMenuItem(
                    value: 'Attendance', child: Text('Attendance')),
                DropdownMenuItem(value: 'Employees', child: Text('Employees')),
                DropdownMenuItem(value: 'Leave', child: Text('Leave')),
                DropdownMenuItem(value: 'Payroll', child: Text('Payroll')),
                DropdownMenuItem(value: 'All Data', child: Text('All Data')),
              ],
              onChanged: (value) {
                // Handle report type change
              },
              decoration: const InputDecoration(
                labelText: 'Report Type',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: 'PDF',
              items: const [
                DropdownMenuItem(value: 'PDF', child: Text('PDF')),
                DropdownMenuItem(value: 'Excel', child: Text('Excel')),
                DropdownMenuItem(value: 'CSV', child: Text('CSV')),
              ],
              onChanged: (value) {
                // Handle format change
              },
              decoration: const InputDecoration(
                labelText: 'Export Format',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _exportReport();
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );
  }

  Color _getDepartmentColor(String department) {
    final colors = {
      'Technology': Colors.blue,
      'Research': Colors.green,
      'Administration': Colors.orange,
      'Finance': Colors.purple,
      'Human Resources': Colors.red,
      'Marketing': Colors.teal,
    };
    return colors[department] ?? Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
        actions: [
          if (widget.isAdmin)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _exportReport,
              tooltip: 'Export Report',
            ),
          if (widget.isAdmin)
            IconButton(
              icon: const Icon(Icons.bar_chart),
              onPressed: _generateCustomReport,
              tooltip: 'Custom Report',
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.access_time), text: 'Attendance'),
            Tab(icon: Icon(Icons.people), text: 'Employees'),
            Tab(icon: Icon(Icons.beach_access), text: 'Leave'),
            Tab(icon: Icon(Icons.payment), text: 'Payroll'),
          ],
        ),
      ),
      body: Column(
        children: [
          // User Welcome Card
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.redAccent,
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
                          'Welcome, ${widget.user['name']}!',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Viewing reports as ${widget.isAdmin ? 'Administrator' : 'Employee'}',
                          style: TextStyle(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.analytics,
                    color: Colors.redAccent,
                    size: 30,
                  ),
                ],
              ),
            ),
          ),

          // Filters
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedTimeRange,
                      items: const [
                        DropdownMenuItem(value: 'Today', child: Text('Today')),
                        DropdownMenuItem(
                            value: 'This Week', child: Text('This Week')),
                        DropdownMenuItem(
                            value: 'This Month', child: Text('This Month')),
                        DropdownMenuItem(
                            value: 'This Quarter', child: Text('This Quarter')),
                        DropdownMenuItem(
                            value: 'This Year', child: Text('This Year')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedTimeRange = value!;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Time Range',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedDepartment,
                      items: const [
                        DropdownMenuItem(
                            value: 'All Departments',
                            child: Text('All Departments')),
                        DropdownMenuItem(
                            value: 'Technology', child: Text('Technology')),
                        DropdownMenuItem(
                            value: 'Research', child: Text('Research')),
                        DropdownMenuItem(
                            value: 'Administration',
                            child: Text('Administration')),
                        DropdownMenuItem(
                            value: 'Finance', child: Text('Finance')),
                        DropdownMenuItem(
                            value: 'Human Resources',
                            child: Text('Human Resources')),
                        DropdownMenuItem(
                            value: 'Marketing', child: Text('Marketing')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedDepartment = value!;
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Department',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.work),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Summary Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildQuickStat('Total Employees', '24', Colors.blue),
                _buildQuickStat('Present Today', '18', Colors.green),
                _buildQuickStat('On Leave', '4', Colors.orange),
                _buildQuickStat('Avg Salary', '18.7K', Colors.purple),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAttendanceTab(),
                _buildEmployeesTab(),
                _buildLeaveTab(),
                _buildPayrollTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceTab() {
    final attendance = _reportData['attendance'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Attendance Overview Cards
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.5,
            children: [
              _buildStatCard('Total Employees',
                  '${attendance['totalEmployees']}', Icons.people, Colors.blue),
              _buildStatCard('Present Today', '${attendance['presentToday']}',
                  Icons.check_circle, Colors.green),
              _buildStatCard('On Leave', '${attendance['onLeave']}',
                  Icons.beach_access, Colors.orange),
              _buildStatCard('Absent', '${attendance['absent']}', Icons.cancel,
                  Colors.red),
            ],
          ),

          const SizedBox(height: 24),

          // Weekly Trend
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Weekly Attendance Trend',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: _buildBarChart(attendance['dailyTrend']),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Late Arrivals
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Late Arrivals This Week',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${attendance['lateArrivals']} employees arrived late',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: attendance['lateArrivals']! /
                        attendance['totalEmployees']!,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.orange),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeesTab() {
    final employees = _reportData['employees'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Employee Stats
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.5,
            children: [
              _buildStatCard(
                  'Total Employees',
                  '${_reportData['attendance']!['totalEmployees']}',
                  Icons.people,
                  Colors.blue),
              _buildStatCard('New Hires', '${employees!['newHires']}',
                  Icons.person_add, Colors.green),
              _buildStatCard('Male', '${employees['byGender']!['Male']}',
                  Icons.male, Colors.blue),
              _buildStatCard('Female', '${employees['byGender']!['Female']}',
                  Icons.female, Colors.pink),
            ],
          ),

          const SizedBox(height: 24),

          // Department Distribution
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Department Distribution',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Column(
                    children:
                        (employees['byDepartment']! as Map<String, dynamic>)
                            .entries
                            .map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _getDepartmentColor(entry.key),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(entry.key),
                            ),
                            Text(
                              '${entry.value} employees',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveTab() {
    final leave = _reportData['leave'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Leave Stats
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.5,
            children: [
              _buildStatCard('Approved', '${leave!['approved']}',
                  Icons.check_circle, Colors.green),
              _buildStatCard('Pending', '${leave['pending']}', Icons.pending,
                  Colors.orange),
              _buildStatCard(
                  'Rejected', '${leave['rejected']}', Icons.cancel, Colors.red),
              _buildStatCard(
                  'Total Requests',
                  '${leave['approved']! + leave['pending']! + leave['rejected']!}',
                  Icons.list_alt,
                  Colors.blue),
            ],
          ),

          const SizedBox(height: 24),

          // Leave Types
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Leave Types Distribution',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Column(
                    children: (leave['byType']! as Map<String, dynamic>)
                        .entries
                        .map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(entry.key),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${entry.value} days',
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayrollTab() {
    final payroll = _reportData['payroll'];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Payroll Stats
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.5,
            children: [
              _buildStatCard(
                  'Total Salary',
                  'ETB ${_formatNumber(payroll!['totalSalary']!)}',
                  Icons.attach_money,
                  Colors.green),
              _buildStatCard(
                  'Avg Salary',
                  'ETB ${_formatNumber(payroll['averageSalary']!)}',
                  Icons.trending_up,
                  Colors.blue),
              _buildStatCard(
                  'Employees',
                  '${_reportData['attendance']!['totalEmployees']}',
                  Icons.people,
                  Colors.orange),
              _buildStatCard('Departments', '6', Icons.work, Colors.purple),
            ],
          ),

          const SizedBox(height: 24),

          // Department Costs
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Department Salary Costs',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Column(
                    children:
                        (payroll['departmentCosts']! as Map<String, dynamic>)
                            .entries
                            .map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _getDepartmentColor(entry.key),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(entry.key),
                            ),
                            Text(
                              'ETB ${_formatNumber(entry.value)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStat(String title, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBarChart(List<int> data) {
    final maxValue = data.reduce((a, b) => a > b ? a : b);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: data.asMap().entries.map((entry) {
        final height = (entry.value / maxValue) * 150;
        return Column(
          children: [
            Container(
              width: 30,
              height: height,
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getDayName(entry.key),
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              '${entry.value}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        );
      }).toList(),
    );
  }

  String _getDayName(int index) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[index];
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}
