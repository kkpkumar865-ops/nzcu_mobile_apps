import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/user_notification_controller.dart';
import 'package:nzcu_user/models/user_notification_model.dart';
import 'package:nzcu_user/notification/notification_controller.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final userNotificationController = Get.find<UserNotificationController>();
  final RefreshController _refreshController = RefreshController();

  @override
  void initState() {
    super.initState();
    // Always fetch fresh notifications when the screen opens
    // to avoid showing stale/cached data from a previous account.
    userNotificationController.fetchNotifications();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkNotificationPermission();
    });
  }

  Future<void> _checkNotificationPermission() async {
    try {
      final notificationController = Get.find<NotificationController>();
      await notificationController.checkPermissions();
    } catch (e) {
      TalkerService.instance.error(
        '❌ NotificationScreen: Failed to check permissions: $e',
      );
    }
  }

  Future<void> _onRefresh() async {
    await userNotificationController.fetchNotifications();
    _refreshController.refreshCompleted();
  }

  Future<void> _onLoading() async {
    await userNotificationController.loadMoreNotifications();
    if (userNotificationController.currentPage.value >=
        userNotificationController.totalPages.value) {
      _refreshController.loadNoData();
    } else {
      _refreshController.loadComplete();
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leadingWidth: 30,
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
        // Loading state
        if (userNotificationController.isLoading.value &&
            userNotificationController.notifications.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        // Error state
        if (userNotificationController.errorMessage.value.isNotEmpty &&
            userNotificationController.notifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 12),
                Text(
                  userNotificationController.errorMessage.value,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(height: 16),
                TextButton.icon(
                  onPressed: () =>
                      userNotificationController.fetchNotifications(),
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry"),
                ),
              ],
            ),
          );
        }

        // Empty state
        if (userNotificationController.notifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  "assets/images/no_notification.png",
                  width: MediaQuery.of(context).size.width * 0.5,
                ),
                const SizedBox(height: 20),
                Text(
                  "No notifications yet",
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "You have no new notifications right now.",
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          );
        }

        // Data state
        final grouped = userNotificationController.grouped;

        // Define the order: Today → Yesterday → Older
        const order = ['Today', 'Yesterday', 'Older'];

        return SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          enablePullUp:
              userNotificationController.currentPage.value <
              userNotificationController.totalPages.value,
          header: const WaterDropHeader(),
          footer: CustomFooter(
            builder: (context, mode) {
              Widget body;
              if (mode == LoadStatus.idle) {
                body = const Text("pull up load");
              } else if (mode == LoadStatus.loading) {
                body = const CircularProgressIndicator();
              } else if (mode == LoadStatus.failed) {
                body = const Text("Load Failed!Click retry!");
              } else if (mode == LoadStatus.canLoading) {
                body = const Text("release to load more");
              } else {
                body = const Text("No more Data");
              }
              return SizedBox(height: 55.0, child: Center(child: body));
            },
          ),
          onRefresh: _onRefresh,
          onLoading: _onLoading,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: order.length,
            itemBuilder: (context, sectionIndex) {
              final label = order[sectionIndex];
              final items = grouped[label];
              if (items == null || items.isEmpty) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (sectionIndex > 0) const SizedBox(height: 24),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B), // Slate 800
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...items.map(
                    (notification) =>
                        _NotificationCard(notification: notification),
                  ),
                ],
              );
            },
          ),
        );
      }),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final UserNotificationModel notification;

  const _NotificationCard({required this.notification});

  String get _notificationType {
    if (notification.dataPayload != null &&
        notification.dataPayload!['type'] != null) {
      return notification.dataPayload!['type'].toString().toLowerCase();
    }
    return 'default';
  }

  /// Pick an icon based on notification type.
  IconData _iconForType(String type) {
    switch (type) {
      case 'payment':
        return Icons.receipt_long;
      case 'order_status':
      case 'ride':
        return Icons.local_taxi;
      case 'promo':
      case 'discount':
        return Icons.discount;
      case 'wallet':
        return Icons.account_balance_wallet;
      default:
        return Icons.notifications;
    }
  }

  /// Pick a color based on notification type.
  Color _colorForType(String type) {
    switch (type) {
      case 'payment':
        return const Color(0xFF10B981); // Emerald 500
      case 'order_status':
      case 'ride':
        return const Color(0xFF3B82F6); // Blue 500
      case 'promo':
      case 'discount':
        return const Color(0xFFF59E0B); // Amber 500
      case 'wallet':
        return const Color(0xFF8B5CF6); // Violet 500
      default:
        return const Color(0xFF64748B); // Slate 500
    }
  }

  String _formatTime(String? createdAt) {
    if (createdAt == null) return '';
    try {
      final date = DateTime.parse(createdAt).toLocal();
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inMinutes < 60) {
        return '${diff.inMinutes} minute${diff.inMinutes == 1 ? '' : 's'} ago';
      } else if (diff.inHours < 24) {
        return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
      } else {
        return DateFormat('MMM d, h:mm a').format(date);
      }
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = _notificationType;
    final color = _colorForType(type);

    return InkWell(
      onTap: () {
        Get.bottomSheet(
          _NotificationDetailSheet(notification: notification),
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Container
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: color.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Icon(_iconForType(type), color: color, size: 24),
                ),
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title ?? 'Notification',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              color: Color(0xFF0F172A), // Slate 900
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (notification.body != null &&
                        notification.body!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        notification.body!,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: const Color(0xFF64748B), // Slate 500
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      _formatTime(notification.createdAt),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: const Color(0xFF94A3B8), // Slate 400
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationDetailSheet extends StatelessWidget {
  final UserNotificationModel notification;

  const _NotificationDetailSheet({required this.notification});

  String _formatTimeLong(String? createdAt) {
    if (createdAt == null) return '';
    try {
      final date = DateTime.parse(createdAt).toLocal();
      return DateFormat('MMMM d, yyyy • h:mm a').format(date);
    } catch (_) {
      return '';
    }
  }

  /// Capitalize first letter of a word (e.g., driverName -> Driver Name)
  String _formatKey(String key) {
    // Insert space before uppercase letters and capitalize first letter
    final spaceAdded = key.replaceAllMapped(
      RegExp(r'(?<=[a-z])[A-Z]'),
      (Match m) => ' ${m.group(0)}',
    );
    if (spaceAdded.isEmpty) return key;
    return spaceAdded.substring(0, 1).toUpperCase() + spaceAdded.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final payload = notification.dataPayload ?? {};
    // Filter out standard non-display keys or empty values
    final displayData = payload.entries.where((e) {
      final k = e.key;
      final v = e.value;
      if (v == null || v.toString().trim().isEmpty) return false;
      if (['type', 'orderId', 'orderType'].contains(k)) return false;
      return true;
    }).toList();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: 24),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Text(
            notification.title ?? 'Notification Details',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins',
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatTimeLong(notification.createdAt),
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 13,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 16),

          if (notification.body != null && notification.body!.isNotEmpty) ...[
            Text(
              notification.body!,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF334155),
                height: 1.5,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 24),
          ],

          if (displayData.isNotEmpty) ...[
            const Divider(height: 1),
            const SizedBox(height: 16),
            const Text(
              'Details',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: displayData.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final key = displayData[index].key;
                  final value = displayData[index].value.toString();

                  // Special formatting for currency if it's a fare
                  final displayValue = key.toLowerCase() == 'fare'
                      ? '₹$value'
                      : value;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          _formatKey(key),
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 14,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          displayValue,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF007AFF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Close',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
