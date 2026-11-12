import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/home_controllers/order_update_controller.dart';
import 'package:nzcu_driver/controllers/home_controllers/ride_request_queue_controller.dart';
import 'package:nzcu_driver/services/notification_services/notification_service.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/utils/navigation_command.dart';
import 'package:nzcu_driver/views/bottomnav/bottomNavMain_screen.dart';
import 'package:nzcu_driver/views/ride_screens/accepted_screen.dart';
import 'package:nzcu_driver/views/ride_screens/widgets/ride_request_card.dart';

// ============================================================
// RIDE REQUEST QUEUE SCREEN
// ============================================================

class RideRequestQueueScreen extends StatefulWidget {
  const RideRequestQueueScreen({super.key});

  static const String routeName = '/ride_request_queue';

  @override
  State<RideRequestQueueScreen> createState() => _RideRequestQueueScreenState();
}

class _RideRequestQueueScreenState extends State<RideRequestQueueScreen> {
  late final RideRequestQueueController queue;
  late final OrderUpdateController orderUpdateController;

  bool _suppressEmptyAutoHome = false;
  bool _isNavigatingHome = false;

  Worker? _navigationWorker;

  // ============================================================
  // INITIALIZATION
  // ============================================================

  @override
  void initState() {
    super.initState();

    queue = Get.find<RideRequestQueueController>();
    orderUpdateController = Get.find<OrderUpdateController>();

    AppLogger.d('🧾 [RideQueue] RideRequestQueueScreen opened');

    queue.isQueueScreenOpen.value = true;

    _setupNavigationListener();
  }

  // ============================================================
  // NAVIGATION LISTENER
  // ============================================================

  void _setupNavigationListener() {
    _navigationWorker = ever(orderUpdateController.shouldNavigate$, (
      bool shouldNavigate,
    ) {
      if (!shouldNavigate || !mounted) return;

      final command = NavigationCommand(
        route: orderUpdateController.navigationRoute,
        arguments: orderUpdateController.navigationArgs,
        clearAll: orderUpdateController.clearAll,
      );

      AppLogger.d('🧾 [RideQueue] Navigation command: $command');

      _handleNavigation(command);
    });
  }

  // ============================================================
  // HANDLE NAVIGATION
  // ============================================================

  void _handleNavigation(NavigationCommand command) {
    if (!mounted) return;

    switch (command.route) {
      case 'bottom_nav':
        queue.clearAll(reason: 'nav_bottom');

        _isNavigatingHome = true;

        Get.offAll(() => BottomnavmainScreen(isOnDuty: true));
        break;

      case 'arriving_screen':
        // Remove queue screen and navigate to ArrivingClient.
        queue.clearAll(reason: 'nav_arriving');

        Get.off(
          () => ArrivingClient(
            rideData: command.arguments,
            typeCheck: command.arguments?['isScheduled'] == true,
          ),
          transition: Transition.rightToLeft,
        );
        break;
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    queue.isQueueScreenOpen.value = false;

    _navigationWorker?.dispose();
    _navigationWorker = null;

    super.dispose();
  }

  // ============================================================
  // NAVIGATE HOME WHEN QUEUE IS EMPTY
  // ============================================================

  void _goHomeIfEmpty() {
    if (!mounted ||
        queue.hasRides ||
        _suppressEmptyAutoHome ||
        _isNavigatingHome) {
      return;
    }

    _isNavigatingHome = true;

    AppLogger.d('🧾 [RideQueue] Queue empty → going home');

    Get.offAll(() => BottomnavmainScreen(isOnDuty: true));
  }

  // ============================================================
  // ACCEPT RIDE
  // ============================================================

  void _acceptRide(RideRequestItem item) {
    final orderId = item.orderId;

    if (queue.acceptingOrderId.value.isNotEmpty) {
      return;
    }

    _suppressEmptyAutoHome = true;

    queue.markAccepting(orderId);

    NotificationService.instance.cancelRideNotification();

    AppLogger.i('✅ [RideQueue] Accept tapped orderId=$orderId');

    // Accept ride through OrderUpdateController.
    // Successful API response handles navigation to ArrivingClient.
    orderUpdateController.updateOrder(
      context: context,
      buttonId: 'accept_button_$orderId',
      orderStatus: 'Accepted',
      orderId: orderId,
      rideData: item.rideData,
      stepControl: 'Accepted',
      successMessage: 'Ride accepted successfully!',
      shouldTriggerNavigation: true,
    );
  }

  // ============================================================
  // DECLINE RIDE
  // ============================================================

  Future<void> _declineRide(RideRequestItem item) async {
    final orderId = item.orderId;

    if (queue.acceptingOrderId.value.isNotEmpty) {
      return;
    }

    NotificationService.instance.cancelRideNotification();

    AppLogger.i('❌ [RideQueue] Decline tapped orderId=$orderId');

    await queue.declineRideNow(orderId, reason: 'decline');

    if (!mounted) return;

    _goHomeIfEmpty();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        CustomToast.showError('Please respond to ride requests first');
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7FB),
        body: SafeArea(
          child: Stack(
            children: [
              // Background gradient.
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFF6F7FB), Color(0xFFFFFFFF)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              Column(
                children: [
                  // ==================================================
                  // HEADER
                  // ==================================================
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_bike, size: 20),

                        const SizedBox(width: 10),

                        const Text(
                          'New ride requests',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const Spacer(),

                        // Ride request count.
                        Obx(
                          () => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${queue.rideRequests.length}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ==================================================
                  // RIDE REQUEST LIST
                  // ==================================================
                  Expanded(
                    child: Obx(() {
                      if (queue.rideRequests.isEmpty) {
                        // Avoid navigation directly during build.
                        if (!_suppressEmptyAutoHome && !_isNavigatingHome) {
                          Future.microtask(_goHomeIfEmpty);
                        }

                        return const SizedBox.shrink();
                      }

                      final accepting = queue.acceptingOrderId.value;

                      final items = queue.rideRequests.toList();

                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];

                          final isThisAccepting = accepting == item.orderId;

                          final isBusy =
                              accepting.isNotEmpty && !isThisAccepting;

                          return RideRequestCard(
                            key: ValueKey(item.orderId),
                            item: item,
                            isBusy: isBusy,
                            isAccepting: isThisAccepting,
                            onAccept: () => _acceptRide(item),
                            onDecline: () => _declineRide(item),
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
