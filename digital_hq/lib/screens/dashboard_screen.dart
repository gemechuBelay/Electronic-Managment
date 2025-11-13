import 'package:flutter/material.dart';
import 'attendance_screen.dart';
import 'team_chat_screen.dart';
import 'employees_screen.dart';
import 'payroll_screen.dart';
import 'reports_screen.dart';
import 'leave_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final bool isAdmin;

  const DashboardScreen({
    super.key,
    required this.user,
    required this.isAdmin,
  });

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.9, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'Admin Dashboard' : 'Employee Dashboard'),
        backgroundColor: widget.isAdmin ? Colors.deepOrange : Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (widget.isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Admin Control Panel')),
                );
              },
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog(context);
              } else if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileScreen(
                      user: widget.user,
                      isAdmin: widget.isAdmin,
                    ),
                  ),
                );
              } else if (value == 'settings') {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings - Coming Soon')),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, size: 20),
                    SizedBox(width: 8),
                    Text('My Profile'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, size: 20),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // User Profile Card with Animation
          ScaleTransition(
            scale: _animation,
            child: Card(
              margin: const EdgeInsets.all(16),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor:
                          widget.isAdmin ? Colors.deepOrange : Colors.blue,
                      radius: 30,
                      child: Text(
                        _getInitials(widget.user['name']),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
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
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            '${widget.user['role']} • ${widget.user['department']}',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          Chip(
                            label: Text(
                              widget.isAdmin ? 'ADMIN' : 'EMPLOYEE',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                            backgroundColor: widget.isAdmin
                                ? Colors.deepOrange
                                : Colors.blue,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Features Grid
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(16),
              children: widget.isAdmin
                  ? _buildAdminFeatures(context)
                  : _buildEmployeeFeatures(context),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAdminFeatures(BuildContext context) {
    return [
      _buildDashboardCard(
        title: 'Attendance',
        subtitle: 'Clock in/out system',
        icon: Icons.access_time,
        color: Colors.orange,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AttendanceScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
      _buildDashboardCard(
        title: 'Team Chat',
        subtitle: 'Communicate with team',
        icon: Icons.chat,
        color: Colors.teal,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TeamChatScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
      _buildDashboardCard(
        title: 'Employees',
        subtitle: 'Manage team members',
        icon: Icons.people,
        color: Colors.green,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EmployeesScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
      _buildDashboardCard(
        title: 'Payroll',
        subtitle: 'Salary management',
        icon: Icons.payment,
        color: Colors.purple,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PayrollScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
      _buildDashboardCard(
        title: 'Reports',
        subtitle: 'View analytics',
        icon: Icons.analytics,
        color: Colors.red,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ReportsScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
      _buildDashboardCard(
        title: 'Leave',
        subtitle: 'Approve requests',
        icon: Icons.beach_access,
        color: Colors.blue,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LeaveScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
    ];
  }

  List<Widget> _buildEmployeeFeatures(BuildContext context) {
    return [
      _buildDashboardCard(
        title: 'Attendance',
        subtitle: 'Clock in/out',
        icon: Icons.access_time,
        color: Colors.orange,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AttendanceScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
      _buildDashboardCard(
        title: 'Team Chat',
        subtitle: 'Talk with colleagues',
        icon: Icons.chat,
        color: Colors.teal,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TeamChatScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
      _buildDashboardCard(
        title: 'Apply Leave',
        subtitle: 'Request time off',
        icon: Icons.beach_access,
        color: Colors.green,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LeaveScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
      _buildDashboardCard(
        title: 'My Profile',
        subtitle: 'View your info',
        icon: Icons.person,
        color: Colors.purple,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProfileScreen(
                user: widget.user,
                isAdmin: widget.isAdmin,
              ),
            ),
          );
        },
      ),
    ];
  }

  Widget _buildDashboardCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final names = name.split(' ');
    if (names.length == 1) return names[0][0].toUpperCase();
    return '${names[0][0]}${names[names.length - 1][0]}'.toUpperCase();
  }
}
