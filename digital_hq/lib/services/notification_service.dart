// lib/services/notification_service.dart
import 'package:flutter/material.dart';

class NotificationService {
  static final List<AppNotification> _notifications = [];
  static ValueNotifier<List<AppNotification>> notificationsNotifier =
      ValueNotifier<List<AppNotification>>(_notifications);

  static void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    notificationsNotifier.value = List.from(_notifications);

    // Show snackbar for important notifications
    if (notification.type == NotificationType.important) {
      // You would use this in a context-aware way
    }
  }

  static void markAsRead(String id) {
    final notification = _notifications.firstWhere((n) => n.id == id);
    notification.isRead = true;
    notificationsNotifier.value = List.from(_notifications);
  }

  static void clearAll() {
    _notifications.clear();
    notificationsNotifier.value = [];
  }

  // Mock data for demo
  static void loadDemoNotifications() {
    _notifications.addAll([
      AppNotification(
        id: '1',
        title: 'Payroll Processed',
        message: 'Your salary for January has been processed',
        type: NotificationType.success,
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: '2',
        title: 'Leave Approved',
        message: 'Your leave request for Feb 15-18 has been approved',
        type: NotificationType.info,
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: '3',
        title: 'Meeting Reminder',
        message: 'Team meeting today at 2:00 PM in Conference Room A',
        type: NotificationType.warning,
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);
    notificationsNotifier.value = List.from(_notifications);
  }
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });
}

enum NotificationType {
  info,
  success,
  warning,
  important,
}

// Add to dashboard_screen.dart - Notification Bell
Widget _buildNotificationBell(BuildContext context) {
  return ValueListenableBuilder<List<AppNotification>>(
    valueListenable: NotificationService.notificationsNotifier,
    builder: (context, notifications, child) {
      final unreadCount = notifications.where((n) => !n.isRead).length;

      return Stack(
        children: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _showNotificationsDialog(context),
          ),
          if (unreadCount > 0)
            Positioned(
              right: 8,
              top: 8,
              child: CircleAvatar(
                radius: 8,
                backgroundColor: Colors.red,
                child: Text(
                  unreadCount > 9 ? '9+' : unreadCount.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ),
        ],
      );
    },
  );
}

void _showNotificationsDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.notifications),
          SizedBox(width: 8),
          Text('Notifications'),
        ],
      ),
      content: ValueListenableBuilder<List<AppNotification>>(
        valueListenable: NotificationService.notificationsNotifier,
        builder: (context, notifications, child) {
          if (notifications.isEmpty) {
            return const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.notifications_off, size: 48, color: Colors.grey),
                SizedBox(height: 16),
                Text('No notifications'),
              ],
            );
          }

          return SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return ListTile(
                  leading: _getNotificationIcon(notification.type),
                  title: Text(notification.title),
                  subtitle: Text(notification.message),
                  trailing: !notification.isRead
                      ? const CircleAvatar(
                          radius: 4, backgroundColor: Colors.red)
                      : null,
                  onTap: () => NotificationService.markAsRead(notification.id),
                );
              },
            ),
          );
        },
      ),
      actions: [
        TextButton(
          onPressed: () => NotificationService.clearAll(),
          child: const Text('Clear All'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Icon _getNotificationIcon(NotificationType type) {
  switch (type) {
    case NotificationType.success:
      return const Icon(Icons.check_circle, color: Colors.green);
    case NotificationType.warning:
      return const Icon(Icons.warning, color: Colors.orange);
    case NotificationType.important:
      return const Icon(Icons.error, color: Colors.red);
    default:
      return const Icon(Icons.info, color: Colors.blue);
  }
}
