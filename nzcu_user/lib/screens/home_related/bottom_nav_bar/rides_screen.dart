import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_user/controller/ride_history_controller.dart';
import 'package:nzcu_user/models/ride_model.dart';
import 'package:nzcu_user/screens/rides_s_related/ride_in_detail.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/waiting_rider_screen.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/screens/home_related/confirm_location_screen.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/choose_ride_screen.dart';
import 'package:nzcu_user/screens/notification_permission_screen.dart';
import 'package:nzcu_user/controller/user_controller.dart';

class RidesScreen extends StatefulWidget {
  const RidesScreen({super.key});

  @override
  State<RidesScreen> createState() => _RidesScreenState();
}

class _RidesScreenState extends State<RidesScreen> {
  final RideHistoryController controller = Get.put(RideHistoryController());
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * .04),
          child: AppFonts.textPoppins(
            context,
            "My Rides",
            w * .05,
            FontWeight.w600,
            AppColors.black,
            TextAlign.center,
            TextOverflow.ellipsis,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.rideHistoryList.isEmpty) {
          return Center(child: CircularProgressIndicator());
        }

        return SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          enablePullUp: controller.hasMoreData.value,
          header: const WaterDropHeader(),
          footer: CustomFooter(
            builder: (BuildContext context, LoadStatus? mode) {
              Widget body;
              if (mode == LoadStatus.idle) {
                body = Text("pull up load");
              } else if (mode == LoadStatus.loading) {
                body = const CircularProgressIndicator(strokeWidth: 2);
              } else if (mode == LoadStatus.failed) {
                body = Text("Load Failed!Click retry!");
              } else if (mode == LoadStatus.canLoading) {
                body = Text("release to load more");
              } else {
                body = Text("No more rides");
              }
              return SizedBox(height: 55.0, child: Center(child: body));
            },
          ),
          onRefresh: () async {
            await controller.fetchAll(isRefresh: true);
            _refreshController.refreshCompleted();
            if (controller.hasMoreData.value) {
              _refreshController.loadComplete();
            } else {
              _refreshController.loadNoData();
            }
          },
          onLoading: () async {
            await controller.loadMoreRides();
            if (controller.hasMoreData.value) {
              _refreshController.loadComplete();
            } else {
              _refreshController.loadNoData();
            }
          },
          child: _buildRidesList(context, w),
        );
      }),
    );
  }

  Widget _buildNoRidesView(BuildContext context, double w) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0),
            child: Image.asset("assets/images/noRides.png"),
          ),
          AppFonts.textPoppins(
            context,
            " No rides yet!",
            w * .055,
            FontWeight.w500,
            AppColors.black,
            TextAlign.start,
            TextOverflow.ellipsis,
            maxLines: 1,
          ),
          SizedBox(height: w * .01),
          AppFonts.textPoppins(
            context,
            "Book now and enjoy the road ahead.",
            w * .04,
            FontWeight.w400,
            AppColors.mediumGray,
            TextAlign.start,
            TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  /// Build the rides list with current ride at top
  Widget _buildRidesList(BuildContext context, double w) {
    final hasCurrentOrder = controller.currentOrder.value != null;
    final hasHistory = controller.rideHistoryList.isNotEmpty;

    if (!hasCurrentOrder && !hasHistory) {
      return _buildNoRidesView(context, w);
    }

    return ListView(
      children: [
        // Current active ride section
        if (hasCurrentOrder) _buildCurrentRideCard(context, w),

        // Ride history section
        if (hasHistory) ...[
          if (hasCurrentOrder)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * .04,
                vertical: w * .02,
              ),
              child: AppFonts.textPoppins(
                context,
                "Ride History",
                w * .04,
                FontWeight.w600,
                AppColors.black,
                TextAlign.start,
                TextOverflow.visible,
              ),
            ),
          ...controller.rideHistoryList.map(
            (ride) => _buildRideItem(context, w, ride),
          ),
        ],
      ],
    );
  }

  /// Build the current active ride card
  Widget _buildCurrentRideCard(BuildContext context, double w) {
    final order = controller.currentOrder.value!;
    final orderStatus = (order['orderStatus'] ?? 'Pending').toString();
    final isScheduled = order['isScheduled'] == true;

    // Format created date
    String formattedDate = "";
    if (order['createdAt'] != null) {
      try {
        final date = DateTime.parse(order['createdAt'].toString()).toLocal();
        formattedDate = DateFormat("MMM d, yyyy • h:mm a").format(date);
      } catch (e) {
        formattedDate = "Just now";
      }
    }

    // Get locations
    final pickupAddress =
        order['startLocation']?['address'] ?? 'Pickup Location';
    final dropAddress = order['endLocation']?['address'] ?? 'Drop Location';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: w * .04, vertical: w * .02),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _getStatusColor(orderStatus),
                ),
              ),
              SizedBox(width: w * 0.02),
              AppFonts.textPoppins(
                context,
                "Current Ride",
                w * .04,
                FontWeight.w600,
                AppColors.black,
                TextAlign.start,
                TextOverflow.visible,
              ),
              Spacer(),
              if (isScheduled)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * 0.02,
                    vertical: w * 0.01,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "Scheduled",
                    style: TextStyle(
                      color: Colors.purple,
                      fontSize: w * 0.028,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: w * 0.02),

          // Card
          GestureDetector(
            onTap: () {
              // Navigate to waiting screen
              Get.to(() => const WaitingRiderScreen());
            },
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(w * .03),
                gradient: LinearGradient(
                  colors: [
                    _getStatusColor(orderStatus).withOpacity(0.05),
                    _getStatusColor(orderStatus).withOpacity(0.15),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: _getStatusColor(orderStatus).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(w * .04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status and Date Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * 0.03,
                            vertical: w * 0.015,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              orderStatus,
                            ).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _getStatusColor(orderStatus),
                                ),
                              ),
                              SizedBox(width: w * 0.015),
                              Text(
                                orderStatus,
                                style: TextStyle(
                                  color: _getStatusColor(orderStatus),
                                  fontSize: w * 0.032,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: "Poppins",
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formattedDate,
                          style: TextStyle(
                            color: AppColors.mediumGray,
                            fontSize: w * 0.028,
                            fontFamily: "Poppins",
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: w * 0.03),
                    Divider(color: Colors.grey[300], thickness: 1),
                    SizedBox(height: w * 0.02),

                    // Pickup Location
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Icon(Icons.circle, color: Colors.green, size: 12),
                            Container(
                              height: w * 0.04,
                              width: 2,
                              color: Colors.grey[300],
                            ),
                          ],
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: AppFonts.textPoppins(
                            context,
                            pickupAddress,
                            w * .032,
                            FontWeight.w400,
                            AppColors.black.withOpacity(0.8),
                            maxLines: 1,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    // Drop Location
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.circle, color: Colors.red, size: 12),
                        SizedBox(width: 8),
                        Expanded(
                          child: AppFonts.textPoppins(
                            context,
                            dropAddress,
                            w * .032,
                            FontWeight.w400,
                            AppColors.black.withOpacity(0.8),
                            maxLines: 1,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: w * 0.03),

                    // View Details Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          "Tap to view →",
                          style: TextStyle(
                            color: _getStatusColor(orderStatus),
                            fontSize: w * 0.03,
                            fontWeight: FontWeight.w500,
                            fontFamily: "Poppins",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideItem(BuildContext context, double w, RideModel ride) {
    // Extract driver info safely
    final driverName = ride.driverId != null && ride.driverId!['name'] != null
        ? ride.driverId!['name'].toString()
        : Get.find<UserController>().user?.name ?? "Driver Not Assigned";

    String? driverImage;
    if (ride.driverId != null) {
      final img = ride.driverId!['image'];
      if (img != null && img.toString().isNotEmpty) {
        if (img.toString().startsWith('http')) {
          driverImage = img.toString();
        } else {
          driverImage = '${ApiPath.baseImageUrl}/${img.toString()}';
        }
      }
    } else {
      // Fallback to user image if driver is not assigned
      final userImg = Get.find<UserController>().user?.image;
      if (userImg != null && userImg.isNotEmpty) {
        if (userImg.startsWith('http')) {
          driverImage = userImg;
        } else {
          driverImage = '${ApiPath.baseImageUrl}/$userImg';
        }
      }
    }

    // Format Date: "Sep 28, 2025 • 6:45 PM"
    String formattedDate = "";
    if (ride.createdAt != null) {
      try {
        final date = DateTime.parse(ride.createdAt!).toLocal();
        formattedDate = DateFormat("MMM d, yyyy • h:mm a").format(date);
      } catch (e) {
        formattedDate = "Unknown Date";
      }
    }

    final isCompleted = ride.orderStatus == 'Completed';
    final isCancelled = ride.orderStatus == 'Cancelled';

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: w * .04, vertical: w * .02),
      child: GestureDetector(
        onTap: () {
          CustomNavigator.push(
            context,
            RideInDetail(ride: ride),
            transition: TransitionType.slideLeft,
          );
        },
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(w * .03),
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                spreadRadius: 1,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(w * .04),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Driver Info & Action Button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar
                    Container(
                      height: w * 0.12,
                      width: w * 0.12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[200],
                        image: driverImage != null
                            ? DecorationImage(
                                image: NetworkImage(driverImage),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: driverImage == null
                          ? Icon(
                              Icons.person,
                              color: Colors.grey,
                              size: w * 0.07,
                            )
                          : null,
                    ),
                    SizedBox(width: w * 0.03),

                    // Name & Date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppFonts.textPoppins(
                            context,
                            driverName,
                            w * .04,
                            FontWeight.w600,
                            AppColors.black,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2),
                          AppFonts.textPoppins(
                            context,
                            formattedDate,
                            w * .03,
                            FontWeight.w400,
                            AppColors.mediumGray,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Action Button (Repeat or Status)
                    if (isCompleted)
                      GestureDetector(
                        onTap: () async {
                          // Check notification permission before ride
                          await NotificationPermissionScreen.ensurePermission(
                            context,
                          );
                          if (!mounted) return;

                          // If this was a rental ride, go to the rental flow
                          if (ride.orderType?.toLowerCase() == 'rental') {
                            CustomNavigator.push(
                              context,
                              RentalScreen(),
                              transition: TransitionType.fade,
                            );
                            return;
                          }

                          // Extract addresses from ride history
                          final pickupAddr =
                              ride.startLocation?['address'] as String?;
                          final dropAddr =
                              ride.endLocation?['address'] as String?;

                          if (pickupAddr != null &&
                              pickupAddr.isNotEmpty &&
                              dropAddr != null &&
                              dropAddr.isNotEmpty) {
                            // Navigate to ConfirmLocationScreen with addresses
                            // Geocoding (address → lat/lng) happens there
                            CustomNavigator.push(
                              context,
                              ConfirmLocationScreen(
                                prefilledPickupAddress: pickupAddr,
                                prefilledDropAddress: dropAddr,
                              ),
                              transition: TransitionType.fade,
                            );
                          } else {
                            CustomSnackbar.showErrorSnackbar(
                              message:
                                  "Location addresses missing for this ride",
                            );
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * 0.04,
                            vertical: w * 0.015,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.cyanAccent.withOpacity(
                              0.2,
                            ), // Light cyan bg
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              "Repeat",
                              style: TextStyle(
                                color: Colors.cyan[700],
                                fontSize: w * 0.035,
                                fontWeight: FontWeight.w600,
                                fontFamily: "Poppins",
                              ),
                            ),
                          ),
                        ),
                      )
                    else if (isCancelled)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: w * 0.04,
                          vertical: w * 0.015,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            "Cancelled",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: w * 0.035,
                              fontWeight: FontWeight.w500,
                              fontFamily: "Poppins",
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: w * 0.04,
                          vertical: w * 0.015,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            ride.orderStatus,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          ride.orderStatus ?? "Active",
                          style: TextStyle(
                            color: _getStatusColor(ride.orderStatus),
                            fontSize: w * 0.035,
                            fontWeight: FontWeight.w600,
                            fontFamily: "Poppins",
                          ),
                        ),
                      ),
                  ],
                ),

                Divider(color: Colors.grey[200], thickness: 1),

                // Pickup Location
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Icon(Icons.circle, color: Colors.green, size: 12),
                        Container(
                          height: w * 0.04,
                          width: 2,
                          color: Colors.grey[300],
                        ),
                      ],
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: AppFonts.textPoppins(
                        context,
                        ride.startLocation?['address'] ?? "Pickup Location",
                        w * .035,
                        FontWeight.w400,
                        AppColors.black.withOpacity(0.8),
                        maxLines: 1,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                // Drop Location
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.circle, color: Colors.red, size: 12),
                    SizedBox(width: 8),
                    Expanded(
                      child: AppFonts.textPoppins(
                        context,
                        ride.endLocation?['address'] ?? "Drop Location",
                        w * .035,
                        FontWeight.w400,
                        AppColors.black.withOpacity(0.8),
                        maxLines: 1,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      case 'Pending':
        return Colors.orange;
      case 'Arriving':
        return Colors.blue;
      case 'Progress':
        return Colors.blueAccent;
      default:
        return AppColors.primaryblue;
    }
  }
}
