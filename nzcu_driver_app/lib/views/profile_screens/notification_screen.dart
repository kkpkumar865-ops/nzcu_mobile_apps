import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_driver/controllers/profile_controllers/notification_controller.dart';
import 'package:nzcu_driver/modals/profile_modals/notification_response.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final NotificationController notificationController;

  @override
  void initState() {
    super.initState();

    notificationController = Get.put(NotificationController());
    notificationController.getNotifications();
  }

  DateTime? _parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return null;
    }

    try {
      return DateTime.parse(dateString).toLocal();
    } catch (_) {
      return null;
    }
  }

  String _formatDateTime(String? dateString) {
    final dateTime = _parseDate(dateString);

    if (dateTime == null) {
      return 'Some time ago';
    }

    final difference = DateTime.now().difference(dateTime);

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      final minutes = difference.inMinutes;
      return '$minutes minute${minutes > 1 ? 's' : ''} ago';
    }

    if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours hour${hours > 1 ? 's' : ''} ago';
    }

    if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days day${days > 1 ? 's' : ''} ago';
    }

    return DateFormat('MMM dd, yyyy').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leadingWidth: 30,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          "Notifications",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Obx(() {
        if (notificationController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (notificationController.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Error: ${notificationController.errorMessage.value}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final response = notificationController.cashResponse.value;
        final notifications = response?.data ?? [];

        if (notifications.isEmpty) {
          return const Center(
            child: Text(
              'No notifications found',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final yesterday = today.subtract(const Duration(days: 1));

        final todayNotifications = <NotificationItem>[];
        final yesterdayNotifications = <NotificationItem>[];
        final olderNotifications = <NotificationItem>[];

        for (final notification in notifications) {
          final date = _parseDate(notification.createdAt);

          if (date != null && DateUtils.isSameDay(date, today)) {
            todayNotifications.add(notification);
          } else if (date != null && DateUtils.isSameDay(date, yesterday)) {
            yesterdayNotifications.add(notification);
          } else {
            olderNotifications.add(notification);
          }
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (todayNotifications.isNotEmpty) ...[
              const Text(
                "Today",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...todayNotifications.map(
                (notification) => NotificationCard(
                  notification: notification,
                  formattedTime: _formatDateTime(notification.createdAt),
                  backgroundColor: const Color(0xFFEFFCFC),
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (yesterdayNotifications.isNotEmpty) ...[
              const Text(
                "Yesterday",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...yesterdayNotifications.map(
                (notification) => NotificationCard(
                  notification: notification,
                  formattedTime: _formatDateTime(notification.createdAt),
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (olderNotifications.isNotEmpty) ...[
              const Text(
                "Older",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...olderNotifications.map(
                (notification) => NotificationCard(
                  notification: notification,
                  formattedTime: _formatDateTime(notification.createdAt),
                  backgroundColor: Colors.white,
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final NotificationItem notification;
  final String formattedTime;
  final Color backgroundColor;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.formattedTime,
    required this.backgroundColor,
  });

  IconData _getIconData(String title) {
    final normalizedTitle = title.toLowerCase();

    if (normalizedTitle.contains('payment') ||
        normalizedTitle.contains('cash') ||
        normalizedTitle.contains('success')) {
      return Icons.payment;
    }

    if (normalizedTitle.contains('cancel')) {
      return Icons.cancel;
    }

    if (normalizedTitle.contains('ride') || normalizedTitle.contains('trip')) {
      return Icons.directions_car;
    }

    if (normalizedTitle.contains('alert') ||
        normalizedTitle.contains('warning')) {
      return Icons.warning;
    }

    if (normalizedTitle.contains('info') ||
        normalizedTitle.contains('update')) {
      return Icons.info;
    }

    return Icons.notifications;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: backgroundColor,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                _getIconData(notification.title ?? ''),
                color: Colors.grey.shade600,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title ?? 'Notification',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.body ?? 'No content',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formattedTime,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      if (notification.seen == false)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'New',
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
