import 'package:flutter/material.dart';

class EmployeesScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final bool isAdmin;

  const EmployeesScreen({
    super.key,
    required this.user,
    required this.isAdmin,
  });

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final List<Employee> _employees = [
    Employee(
      id: '1',
      name: 'John Doe',
      age: 30,
      gender: 'Male',
      qualification: 'Masters',
      department: 'Technology',
      email: 'john.doe@eworeda.com',
      password: 'john123',
      dateJoined: DateTime(2024, 1, 15),
    ),
    Employee(
      id: '2',
      name: 'Jane Smith',
      age: 28,
      gender: 'Female',
      qualification: 'PhD',
      department: 'Research',
      email: 'jane.smith@eworeda.com',
      password: 'jane456',
      dateJoined: DateTime(2024, 2, 10),
    ),
    Employee(
      id: '3',
      name: 'Mike Johnson',
      age: 35,
      gender: 'Male',
      qualification: 'Degree',
      department: 'Finance',
      email: 'mike.johnson@eworeda.com',
      password: 'mike789',
      dateJoined: DateTime(2024, 3, 1),
    ),
  ];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  String _selectedGender = 'Male';
  String _selectedQualification = 'Degree';
  String _selectedDepartment = 'Technology';
  final TextEditingController _emailController = TextEditingController();

  void _addNewEmployee() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Register New Employee'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _ageController,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                items: ['Male', 'Female'].map((String value) {
                  return DropdownMenuItem(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Gender',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedQualification,
                items:
                    ['Diploma', 'Degree', 'Masters', 'PhD'].map((String value) {
                  return DropdownMenuItem(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedQualification = value!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Qualification',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedDepartment,
                items: [
                  'Technology',
                  'Research',
                  'Administration',
                  'Finance',
                  'Human Resources',
                  'Marketing'
                ].map((String value) {
                  return DropdownMenuItem(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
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
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _registerEmployee,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Register Employee'),
          ),
        ],
      ),
    );
  }

  void _registerEmployee() {
    if (_nameController.text.isEmpty ||
        _ageController.text.isEmpty ||
        _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final String generatedPassword = _generatePassword(_nameController.text);

    final newEmployee = Employee(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      age: int.parse(_ageController.text),
      gender: _selectedGender,
      qualification: _selectedQualification,
      department: _selectedDepartment,
      email: _emailController.text,
      password: generatedPassword,
      dateJoined: DateTime.now(),
    );

    setState(() {
      _employees.add(newEmployee);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Employee registered successfully!',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Generated Password: $generatedPassword'),
            const Text('Please share this password with the employee.'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 5),
      ),
    );

    _nameController.clear();
    _ageController.clear();
    _emailController.clear();
    Navigator.pop(context);
  }

  String _generatePassword(String name) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final namePart = name.split(' ').first.toLowerCase();
    final numbers = timestamp.substring(timestamp.length - 3);
    return '$namePart$numbers';
  }

  void _removeEmployee(String employeeId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Employee'),
        content: const Text(
            'Are you sure you want to remove this employee? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _employees.removeWhere((emp) => emp.id == employeeId);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Employee removed successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _viewEmployeeDetails(Employee employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Employee Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: CircleAvatar(
                  backgroundColor: _getDepartmentColor(employee.department),
                  radius: 40,
                  child: Text(
                    employee.name[0],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Name', employee.name),
              _buildDetailRow('Age', '${employee.age} years'),
              _buildDetailRow('Gender', employee.gender),
              _buildDetailRow('Qualification', employee.qualification),
              _buildDetailRow('Department', employee.department),
              _buildDetailRow('Email', employee.email),
              _buildDetailRow('Password', employee.password),
              _buildDetailRow('Employee ID', employee.id),
              _buildDetailRow('Date Joined',
                  '${employee.dateJoined.day}/${employee.dateJoined.month}/${employee.dateJoined.year}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Management'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (widget.isAdmin)
            IconButton(
              icon: const Icon(Icons.person_add),
              onPressed: _addNewEmployee,
              tooltip: 'Add New Employee',
            ),
        ],
      ),
      body: Column(
        children: [
          // Welcome Card
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.green,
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
                          'You are viewing as ${widget.isAdmin ? 'Admin' : 'Manager'}',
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

          // Statistics Card
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatCard('Total Employees',
                      _employees.length.toString(), Colors.blue, Icons.people),
                  _buildStatCard(
                    'Active Today',
                    '${_employees.length}',
                    Colors.green,
                    Icons.check_circle,
                  ),
                  _buildStatCard(
                    'Departments',
                    '6',
                    Colors.orange,
                    Icons.work,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Employees List Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'All Employees (${_employees.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (widget.isAdmin)
                  ElevatedButton.icon(
                    onPressed: _addNewEmployee,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Add Employee'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Employees List
          Expanded(
            child: _employees.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline,
                            size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No Employees Registered',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        Text(
                          'Tap the + button to add employees',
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
                            backgroundColor:
                                _getDepartmentColor(employee.department),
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
                                  '${employee.department} • ${employee.qualification}'),
                              Text(
                                'Joined: ${employee.dateJoined.day}/${employee.dateJoined.month}/${employee.dateJoined.year}',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                          trailing: widget.isAdmin
                              ? IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () => _removeEmployee(employee.id),
                                  tooltip: 'Remove Employee',
                                )
                              : const Icon(Icons.visibility,
                                  color: Colors.grey),
                          onTap: () => _viewEmployeeDetails(employee),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton(
              onPressed: _addNewEmployee,
              backgroundColor: Colors.green,
              child: const Icon(Icons.person_add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildStatCard(
      String title, String value, Color color, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Color _getDepartmentColor(String department) {
    switch (department) {
      case 'Technology':
        return Colors.blue;
      case 'Research':
        return Colors.purple;
      case 'Administration':
        return Colors.orange;
      case 'Finance':
        return Colors.green;
      case 'Human Resources':
        return Colors.red;
      case 'Marketing':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }
}

class Employee {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String qualification;
  final String department;
  final String email;
  final String password;
  final DateTime dateJoined;

  Employee({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.qualification,
    required this.department,
    required this.email,
    required this.password,
    required this.dateJoined,
  });
}
