import 'package:flutter/material.dart';

class LeaveScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final bool isAdmin;

  const LeaveScreen({
    super.key,
    required this.user,
    required this.isAdmin,
  });

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final List<LeaveRequest> _leaveRequests = [];
  final List<LeaveRequest> _pendingRequests = [];

  // Form controllers
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  String _selectedLeaveType = 'Annual Leave';
  int _selectedDays = 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.isAdmin ? 3 : 2, vsync: this);
    _loadMockData();
  }

  void _loadMockData() {
    // Mock leave requests
    _leaveRequests.addAll([
      LeaveRequest(
        id: '1',
        employeeName: 'John Doe',
        employeeId: 'EMP001',
        leaveType: 'Annual Leave',
        startDate: DateTime.now().subtract(const Duration(days: 5)),
        endDate: DateTime.now().subtract(const Duration(days: 3)),
        reason: 'Family vacation',
        status: LeaveStatus.approved,
        appliedDate: DateTime.now().subtract(const Duration(days: 10)),
        days: 3,
      ),
      LeaveRequest(
        id: '2',
        employeeName: 'Jane Smith',
        employeeId: 'EMP002',
        leaveType: 'Sick Leave',
        startDate: DateTime.now().add(const Duration(days: 2)),
        endDate: DateTime.now().add(const Duration(days: 4)),
        reason: 'Medical appointment',
        status: LeaveStatus.pending,
        appliedDate: DateTime.now().subtract(const Duration(days: 1)),
        days: 3,
      ),
      LeaveRequest(
        id: '3',
        employeeName: 'Mike Johnson',
        employeeId: 'EMP003',
        leaveType: 'Emergency Leave',
        startDate: DateTime.now().subtract(const Duration(days: 1)),
        endDate: DateTime.now().add(const Duration(days: 1)),
        reason: 'Family emergency',
        status: LeaveStatus.approved,
        appliedDate: DateTime.now().subtract(const Duration(days: 2)),
        days: 3,
      ),
    ]);

    // Mock pending requests for admin
    if (widget.isAdmin) {
      _pendingRequests.addAll([
        LeaveRequest(
          id: '4',
          employeeName: 'Sarah Wilson',
          employeeId: 'EMP004',
          leaveType: 'Annual Leave',
          startDate: DateTime.now().add(const Duration(days: 5)),
          endDate: DateTime.now().add(const Duration(days: 10)),
          reason: 'Holiday trip with family',
          status: LeaveStatus.pending,
          appliedDate: DateTime.now().subtract(const Duration(days: 1)),
          days: 6,
        ),
        LeaveRequest(
          id: '5',
          employeeName: 'David Brown',
          employeeId: 'EMP005',
          leaveType: 'Sick Leave',
          startDate: DateTime.now().add(const Duration(days: 1)),
          endDate: DateTime.now().add(const Duration(days: 3)),
          reason: 'Medical treatment',
          status: LeaveStatus.pending,
          appliedDate: DateTime.now(),
          days: 3,
        ),
      ]);
    }
  }

  void _applyForLeave() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply for Leave'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedLeaveType,
                items: [
                  'Annual Leave',
                  'Sick Leave',
                  'Emergency Leave',
                  'Maternity Leave',
                  'Paternity Leave',
                  'Study Leave'
                ].map((String value) {
                  return DropdownMenuItem(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedLeaveType = value!;
                  });
                },
                decoration: const InputDecoration(
                  labelText: 'Leave Type',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _startDateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Start Date',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => _selectDate(_startDateController, true),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _endDateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'End Date',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => _selectDate(_endDateController, false),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Reason for Leave',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              if (_selectedDays > 0)
                Text(
                  'Total Days: $_selectedDays',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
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
            onPressed: _submitLeaveRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(
      TextEditingController controller, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: isStartDate
          ? DateTime.now()
          : DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime(DateTime.now().year + 1),
    );

    if (picked != null) {
      controller.text = "${picked.day}/${picked.month}/${picked.year}";

      // Calculate days if both dates are selected
      if (_startDateController.text.isNotEmpty &&
          _endDateController.text.isNotEmpty) {
        _calculateDays();
      }
    }
  }

  void _calculateDays() {
    try {
      final startParts = _startDateController.text.split('/');
      final endParts = _endDateController.text.split('/');

      final startDate = DateTime(
        int.parse(startParts[2]),
        int.parse(startParts[1]),
        int.parse(startParts[0]),
      );

      final endDate = DateTime(
        int.parse(endParts[2]),
        int.parse(endParts[1]),
        int.parse(endParts[0]),
      );

      final difference = endDate.difference(startDate).inDays + 1;
      setState(() {
        _selectedDays = difference;
      });
    } catch (e) {
      setState(() {
        _selectedDays = 0;
      });
    }
  }

  void _submitLeaveRequest() {
    if (_startDateController.text.isEmpty ||
        _endDateController.text.isEmpty ||
        _reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final newRequest = LeaveRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      employeeName: widget.user['name'],
      employeeId: widget.user['id'] ?? 'EMP000',
      leaveType: _selectedLeaveType,
      startDate: _parseDate(_startDateController.text),
      endDate: _parseDate(_endDateController.text),
      reason: _reasonController.text,
      status: LeaveStatus.pending,
      appliedDate: DateTime.now(),
      days: _selectedDays,
    );

    setState(() {
      _leaveRequests.insert(0, newRequest);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Leave request submitted successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    // Clear form
    _startDateController.clear();
    _endDateController.clear();
    _reasonController.clear();
    _selectedDays = 1;
    Navigator.pop(context);
  }

  DateTime _parseDate(String dateString) {
    final parts = dateString.split('/');
    return DateTime(
      int.parse(parts[2]),
      int.parse(parts[1]),
      int.parse(parts[0]),
    );
  }

  void _updateLeaveStatus(String requestId, LeaveStatus status) {
    setState(() {
      final request = _leaveRequests.firstWhere((req) => req.id == requestId);
      request.status = status;

      if (widget.isAdmin) {
        _pendingRequests.removeWhere((req) => req.id == requestId);
      }
    });

    final statusText = status == LeaveStatus.approved ? 'approved' : 'rejected';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Leave request $statusText'),
        backgroundColor:
            status == LeaveStatus.approved ? Colors.green : Colors.red,
      ),
    );
  }

  Color _getStatusColor(LeaveStatus status) {
    switch (status) {
      case LeaveStatus.approved:
        return Colors.green;
      case LeaveStatus.pending:
        return Colors.orange;
      case LeaveStatus.rejected:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(LeaveStatus status) {
    switch (status) {
      case LeaveStatus.approved:
        return Icons.check_circle;
      case LeaveStatus.pending:
        return Icons.pending;
      case LeaveStatus.rejected:
        return Icons.cancel;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'Leave Management' : 'My Leave'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          tabs: widget.isAdmin
              ? const [
                  Tab(icon: Icon(Icons.list_alt), text: 'All Leaves'),
                  Tab(icon: Icon(Icons.pending), text: 'Pending'),
                  Tab(icon: Icon(Icons.history), text: 'History'),
                ]
              : const [
                  Tab(icon: Icon(Icons.list_alt), text: 'My Leaves'),
                  Tab(icon: Icon(Icons.history), text: 'History'),
                ],
        ),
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
                    backgroundColor: Colors.teal,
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
                  if (!widget.isAdmin)
                    ElevatedButton.icon(
                      onPressed: _applyForLeave,
                      icon: const Icon(Icons.add),
                      label: const Text('Apply Leave'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Leave Statistics
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLeaveStat('Total', _leaveRequests.length.toString(),
                    Icons.list_alt, Colors.blue),
                _buildLeaveStat(
                    'Approved',
                    _leaveRequests
                        .where((req) => req.status == LeaveStatus.approved)
                        .length
                        .toString(),
                    Icons.check_circle,
                    Colors.green),
                _buildLeaveStat(
                    'Pending',
                    _leaveRequests
                        .where((req) => req.status == LeaveStatus.pending)
                        .length
                        .toString(),
                    Icons.pending,
                    Colors.orange),
                if (widget.isAdmin)
                  _buildLeaveStat(
                      'To Review',
                      _pendingRequests.length.toString(),
                      Icons.reviews,
                      Colors.red),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: widget.isAdmin
                  ? [
                      _buildAllLeavesTab(),
                      _buildPendingRequestsTab(),
                      _buildHistoryTab(),
                    ]
                  : [
                      _buildMyLeavesTab(),
                      _buildHistoryTab(),
                    ],
            ),
          ),
        ],
      ),
      floatingActionButton: !widget.isAdmin
          ? FloatingActionButton(
              onPressed: _applyForLeave,
              backgroundColor: Colors.teal,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildAllLeavesTab() {
    return _buildLeaveList(_leaveRequests, true);
  }

  Widget _buildPendingRequestsTab() {
    return _buildLeaveList(_pendingRequests, true);
  }

  Widget _buildMyLeavesTab() {
    final myLeaves = _leaveRequests
        .where((req) => req.employeeName == widget.user['name'])
        .toList();
    return _buildLeaveList(myLeaves, false);
  }

  Widget _buildHistoryTab() {
    final history = _leaveRequests
        .where((req) => req.status != LeaveStatus.pending)
        .toList();
    return _buildLeaveList(history, false);
  }

  Widget _buildLeaveList(List<LeaveRequest> requests, bool showActions) {
    if (requests.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.beach_access, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No Leave Requests',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            Text(
              'All caught up!',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _getStatusColor(request.status),
              child: Icon(_getStatusIcon(request.status),
                  color: Colors.white, size: 20),
            ),
            title: Text(
              request.leaveType,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showActions) Text('Employee: ${request.employeeName}'),
                Text(
                    '${_formatDate(request.startDate)} - ${_formatDate(request.endDate)}'),
                Text('${request.days} day${request.days > 1 ? 's' : ''}'),
                Text(
                  request.reason,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            trailing: showActions && request.status == LeaveStatus.pending
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => _updateLeaveStatus(
                            request.id, LeaveStatus.approved),
                        tooltip: 'Approve',
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => _updateLeaveStatus(
                            request.id, LeaveStatus.rejected),
                        tooltip: 'Reject',
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildLeaveStat(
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
        const SizedBox(height: 4),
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    _tabController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _reasonController.dispose();
    super.dispose();
  }
}

class LeaveRequest {
  String id;
  String employeeName;
  String employeeId;
  String leaveType;
  DateTime startDate;
  DateTime endDate;
  String reason;
  LeaveStatus status;
  DateTime appliedDate;
  int days;

  LeaveRequest({
    required this.id,
    required this.employeeName,
    required this.employeeId,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    required this.appliedDate,
    required this.days,
  });
}

enum LeaveStatus {
  pending,
  approved,
  rejected,
}
