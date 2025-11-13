import 'package:flutter/material.dart';

class AttendanceScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final bool isAdmin;

  const AttendanceScreen({
    super.key,
    required this.user,
    required this.isAdmin,
  });

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  bool _isClockedIn = false;
  String _status = 'Ready to clock in';
  DateTime? _clockInTime;
  DateTime? _clockOutTime;
  final List<AttendanceRecord> _attendanceHistory = []; // ✅ FIXED: final field

  void _toggleAttendance() {
    setState(() {
      _isClockedIn = !_isClockedIn;
      if (_isClockedIn) {
        _clockInTime = DateTime.now();
        _status = 'Clocked In ✅';
        // Add to history
        _attendanceHistory.insert(
          0,
          AttendanceRecord(
            date: DateTime.now(),
            clockIn: _clockInTime,
            clockOut: null,
            status: 'Present',
          ),
        );
      } else {
        _clockOutTime = DateTime.now();
        _status = 'Clocked Out ❌';
        // Update the latest record
        if (_attendanceHistory.isNotEmpty) {
          _attendanceHistory.first.clockOut = _clockOutTime;
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isClockedIn
            ? 'Successfully clocked in at ${_formatTime(_clockInTime)}!'
            : 'Successfully clocked out at ${_formatTime(_clockOutTime)}!'),
        backgroundColor: _isClockedIn ? Colors.green : Colors.blue,
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '--:--';
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Late':
        return Colors.orange;
      case 'Absent':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: widget.isAdmin ? 2 : 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Attendance'),
          backgroundColor: Colors.orangeAccent,
          foregroundColor: Colors.white,
          bottom: widget.isAdmin
              ? const TabBar(
                  tabs: [
                    Tab(icon: Icon(Icons.timer), text: 'My Attendance'),
                    Tab(icon: Icon(Icons.people), text: 'Team Attendance'),
                  ],
                )
              : null,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Info Card
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.orangeAccent,
                        radius: 25,
                        child: Text(
                          widget.user['name']?[0] ?? '?',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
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
                              widget.user['name'] ?? 'Unknown User',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${widget.user['role'] ?? 'Unknown Role'} • ${widget.user['department'] ?? 'Unknown Department'}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.isAdmin)
                        const Chip(
                          label: Text('ADMIN',
                              style: TextStyle(color: Colors.white)),
                          backgroundColor: Colors.deepOrange,
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Quick Stats for Admin
              if (widget.isAdmin)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem('Present Today', '24', Colors.green),
                        _buildStatItem('Late', '3', Colors.orange),
                        _buildStatItem('Absent', '2', Colors.red),
                        _buildStatItem('Total', '29', Colors.blue),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Tab Content
              Expanded(
                child: widget.isAdmin
                    ? TabBarView(
                        children: [
                          // My Attendance Tab
                          _buildMyAttendanceTab(),

                          // Team Attendance Tab
                          _buildTeamAttendanceTab(),
                        ],
                      )
                    : _buildMyAttendanceTab(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyAttendanceTab() {
    return Column(
      children: [
        // Current Status Card
        Card(
          color: _isClockedIn ? Colors.green[50] : Colors.blue[50],
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Icon(
                  _isClockedIn ? Icons.fingerprint : Icons.timer_off,
                  size: 60,
                  color: _isClockedIn ? Colors.green : Colors.blue,
                ),
                const SizedBox(height: 16),
                Text(
                  _status,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _isClockedIn ? Colors.green : Colors.blue,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isClockedIn
                      ? 'You are currently working'
                      : 'You are currently off duty',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 20),

                // Time Display
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Clock In',
                            style: TextStyle(color: Colors.grey)),
                        Text(_formatTime(_clockInTime),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Clock Out',
                            style: TextStyle(color: Colors.grey)),
                        Text(_formatTime(_clockOutTime),
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Action Button
                ElevatedButton.icon(
                  onPressed: _toggleAttendance,
                  icon: Icon(_isClockedIn ? Icons.logout : Icons.login),
                  label: Text(_isClockedIn ? 'Clock Out' : 'Clock In'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isClockedIn ? Colors.blue : Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 16),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Attendance History
        const Text(
          'Recent Attendance',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        Expanded(
          child: _attendanceHistory.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 60, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No attendance records yet'),
                      Text('Clock in to start tracking',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _attendanceHistory.length,
                  itemBuilder: (context, index) {
                    final record = _attendanceHistory[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getStatusColor(record.status),
                          child: const Icon(Icons.schedule,
                              color: Colors.white, size: 20),
                        ),
                        title: Text(_formatDate(record.date)),
                        subtitle: Text(
                            'In: ${_formatTime(record.clockIn)} • Out: ${_formatTime(record.clockOut)}'),
                        trailing: Chip(
                          label: Text(record.status,
                              style: const TextStyle(color: Colors.white)),
                          backgroundColor: _getStatusColor(record.status),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTeamAttendanceTab() {
    // Mock team data for admin view
    final teamAttendance = [
      {
        'name': 'John Doe',
        'status': 'Present',
        'time': '08:00',
        'department': 'Technology'
      },
      {
        'name': 'Jane Smith',
        'status': 'Late',
        'time': '09:15',
        'department': 'Research'
      },
      {
        'name': 'Mike Johnson',
        'status': 'Present',
        'time': '08:05',
        'department': 'Finance'
      },
      {
        'name': 'Sarah Wilson',
        'status': 'Absent',
        'time': '--:--',
        'department': 'HR'
      },
      {
        'name': 'David Brown',
        'status': 'Present',
        'time': '08:10',
        'department': 'Technology'
      },
    ];

    return Column(
      children: [
        // Team Summary
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTeamStat('Present', '18', Colors.green),
                _buildTeamStat('Late', '4', Colors.orange),
                _buildTeamStat('Absent', '2', Colors.red),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Team List
        Expanded(
          child: ListView.builder(
            itemCount: teamAttendance.length,
            itemBuilder: (context, index) {
              final employee = teamAttendance[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(employee['status']!),
                    child: Text(
                      employee['name']![0],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(employee['name']!),
                  subtitle:
                      Text('${employee['department']!} • ${employee['time']!}'),
                  trailing: Chip(
                    label: Text(employee['status']!,
                        style: const TextStyle(color: Colors.white)),
                    backgroundColor: _getStatusColor(employee['status']!),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String title, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha(40), // ✅ FIXED: withOpacity deprecated
            shape: BoxShape.circle,
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildTeamStat(String title, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }
}

class AttendanceRecord {
  DateTime date;
  DateTime? clockIn;
  DateTime? clockOut;
  String status;

  AttendanceRecord({
    required this.date,
    required this.clockIn,
    required this.clockOut,
    required this.status,
  });
}
