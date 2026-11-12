import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:nzcu_driver/controllers/home_controllers/controllers.dart';
import 'package:nzcu_driver/controllers/rides_controllers/rieds_history_controller.dart';
import 'package:nzcu_driver/modals/home_modals/ride_history_response.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/views/ride_screens/trip_details_screen.dart';

class RidehistoryScreen extends StatefulWidget {
  const RidehistoryScreen({super.key});

  @override
  State<RidehistoryScreen> createState() => _RidehistoryScreenState();
}

class _RidehistoryScreenState extends State<RidehistoryScreen>
    with TickerProviderStateMixin {
  late final RiedsHistoryController riedsHistoryController;
  late final Controllers currentTabBar;
  late final TabController _tabController;

  final List<String> _tabStatuses = ['', 'Completed', 'Cancelled'];

  String _currentStatus = '';
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    riedsHistoryController = Get.find<RiedsHistoryController>();
    currentTabBar = Get.find<Controllers>();

    _tabController = TabController(length: _tabStatuses.length, vsync: this);

    _tabController.addListener(_handleTabChange);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchDataForCurrentTab();
    });
  }

  void _handleTabChange() {
    if (_selectedIndex == _tabController.index) return;

    _selectedIndex = _tabController.index;
    _currentStatus = _tabStatuses[_selectedIndex];

    currentTabBar.currentTabIndex.value = _selectedIndex;

    _fetchDataForCurrentTab();
  }

  Future<void> _fetchDataForCurrentTab() async {
    await riedsHistoryController.getHistoryMethod(status: _currentStatus);
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  Map<String, String> _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) {
      return {'date': '', 'time': ''};
    }

    final localDateTime = dateTime.toLocal();

    return {
      'date': DateFormat('MMM dd, yyyy').format(localDateTime),
      'time': DateFormat('h:mm a').format(localDateTime),
    };
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leadingWidth: w * 0.010,
        leading: const SizedBox(),
        title:
            AppFonts.textPoppins(
                  context,
                  'Ride History',
                  w * 0.05,
                  FontWeight.w600,
                  AppColors.black,
                  TextAlign.center,
                  TextOverflow.ellipsis,
                  maxLines: 1,
                )
                .animate()
                .fade(duration: 800.ms, curve: Curves.easeInOut)
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1, 1),
                ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: w * 0.04,
              vertical: w * 0.03,
            ),
            child:
                Container(
                      height: w * 0.11,
                      width: w,
                      decoration: BoxDecoration(
                        color: AppColors.lightGray.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(w * 0.035),
                        border: Border.all(
                          color: AppColors.black.withValues(alpha: 0.4),
                          width: w * 0.002,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(w * 0.005),
                        child: TabBar(
                          controller: _tabController,
                          indicator: BoxDecoration(
                            color: AppColors.primaryRed,
                            borderRadius: BorderRadius.circular(w * 0.03),
                          ),
                          indicatorColor: AppColors.darkGray,
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerHeight: 0,
                          labelColor: AppColors.white,
                          unselectedLabelColor: AppColors.darkGray.withValues(
                            alpha: 0.4,
                          ),
                          labelStyle: TextStyle(
                            fontSize: w * 0.034,
                            fontWeight: FontWeight.bold,
                          ),
                          tabs: const [
                            Tab(text: 'New trip'),
                            Tab(text: 'Completed'),
                            Tab(text: 'Cancelled'),
                          ],
                        ),
                      ),
                    )
                    .animate()
                    .fade(duration: 820.ms, curve: Curves.easeInOut)
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                    ),
          ),
          Divider(
            color: AppColors.mediumGray.withValues(alpha: 0.4),
            thickness: w * 0.002,
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRideListView(apiStatus: '', tabLabel: 'New trip'),
                _buildRideListView(
                  apiStatus: 'Completed',
                  tabLabel: 'Completed',
                ),
                _buildRideListView(
                  apiStatus: 'Cancelled',
                  tabLabel: 'Cancelled',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideListView({
    required String apiStatus,
    required String tabLabel,
  }) {
    final w = MediaQuery.sizeOf(context).width;

    return Obx(() {
      final isActiveTab = _currentStatus == apiStatus;

      if (isActiveTab && riedsHistoryController.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: AppColors.primaryRed),
        );
      }

      if (isActiveTab && riedsHistoryController.errorMessage.value.isNotEmpty) {
        return _buildErrorView(
          w,
          riedsHistoryController.errorMessage.value,
          apiStatus,
        );
      }

      var rides = riedsHistoryController.transactionsres.value?.data ?? [];

      if (apiStatus.isEmpty) {
        rides = rides.reversed.toList();
      }

      if (rides.isEmpty) {
        return _buildEmptyView(w, tabLabel, apiStatus);
      }

      return RefreshIndicator(
        onRefresh: () async {
          await riedsHistoryController.getHistoryMethod(status: apiStatus);
        },
        color: AppColors.primaryRed,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.04,
            vertical: w * 0.02,
          ),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: rides.length,
            itemBuilder: (context, index) {
              final ride = rides[index];

              return Padding(
                padding: EdgeInsets.only(bottom: w * 0.06),
                child: _buildRideCard(ride, w)
                    .animate()
                    .fade(duration: 400.ms, curve: Curves.easeInOut)
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                    ),
              );
            },
          ),
        ),
      );
    });
  }

  Widget _buildErrorView(double w, String errorMessage, String apiStatus) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(w * 0.05),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppFonts.textPoppins(
              context,
              'Error',
              w * 0.045,
              FontWeight.w600,
              AppColors.primaryRed,
              TextAlign.center,
              TextOverflow.ellipsis,
              maxLines: 1,
            ),
            SizedBox(height: w * 0.02),
            AppFonts.textPoppins(
              context,
              errorMessage,
              w * 0.035,
              FontWeight.w400,
              AppColors.black.withValues(alpha: 0.6),
              TextAlign.center,
              TextOverflow.ellipsis,
              maxLines: 3,
            ),
            SizedBox(height: w * 0.04),
            ElevatedButton(
              onPressed: () {
                riedsHistoryController.getHistoryMethod(status: apiStatus);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(w * 0.03),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.06,
                  vertical: w * 0.02,
                ),
                child: AppFonts.textPoppins(
                  context,
                  'Retry',
                  w * 0.035,
                  FontWeight.w600,
                  AppColors.white,
                  TextAlign.center,
                  TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView(double w, String tabLabel, String apiStatus) {
    return RefreshIndicator(
      onRefresh: () async {
        await riedsHistoryController.getHistoryMethod(status: apiStatus);
      },
      color: AppColors.primaryRed,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: w * 0.3),
          Center(
            child: AppFonts.textPoppins(
              context,
              'No $tabLabel rides found',
              w * 0.045,
              FontWeight.w500,
              AppColors.black.withValues(alpha: 0.6),
              TextAlign.center,
              TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideCard(Datum ride, double w) {
    final actualStatus = ride.orderStatus ?? 'Unknown';
    final normalizedStatus = actualStatus.trim().toLowerCase();

    final isCompleted = normalizedStatus == 'completed';
    final isCancelled = normalizedStatus == 'cancelled';
    final isPending =
        normalizedStatus == 'pending' || normalizedStatus == 'accepted';

    final statusColor = isCancelled
        ? const Color(0xFFE02D3C)
        : isCompleted
        ? Colors.green
        : AppColors.textBlueColor;

    final dateInfo = _formatDateTime(ride.createdAt);

    return InkWell(
      onTap: () {
        Get.to(() => TripDetailsScreen(ride: ride));
      },
      child: Container(
        width: w,
        decoration: BoxDecoration(
          color: AppColors.lightGray.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(w * 0.035),
          border: Border.all(
            color: AppColors.black.withValues(alpha: 0.1),
            width: w * 0.002,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.04,
            vertical: w * 0.03,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: AppFonts.textPoppins(
                                context,
                                isPending ? 'New trip' : actualStatus,
                                w * 0.035,
                                FontWeight.w600,
                                statusColor,
                                TextAlign.start,
                                TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            AppFonts.textPoppins(
                              context,
                              ' : ',
                              w * 0.030,
                              FontWeight.w600,
                              statusColor,
                              TextAlign.center,
                              TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            AppFonts.textPoppins(
                              context,
                              dateInfo['time']!,
                              w * 0.035,
                              FontWeight.w600,
                              statusColor,
                              TextAlign.center,
                              TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                        SizedBox(height: w * 0.01),
                        AppFonts.textPoppins(
                          context,
                          dateInfo['date']!,
                          w * 0.028,
                          FontWeight.w400,
                          AppColors.black.withValues(alpha: 0.5),
                          TextAlign.start,
                          TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                  if (!isCancelled)
                    AppFonts.textPoppins(
                      context,
                      '₹${ride.totalFare?.toStringAsFixed(2) ?? '0.00'}',
                      w * 0.042,
                      FontWeight.w600,
                      AppColors.black,
                      TextAlign.center,
                      TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                ],
              ),
              SizedBox(height: w * 0.015),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: AppFonts.textPoppins(
                      context,
                      ride.userId?.name ?? 'Unknown',
                      w * 0.032,
                      FontWeight.w600,
                      AppColors.black.withValues(alpha: 0.5),
                      TextAlign.start,
                      TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  if (!isCancelled)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (ride.paymentMethod?.toLowerCase() == 'cash')
                          Image.asset(
                            'assets/images/moneyss.png',
                            height: w * 0.05,
                            width: w * 0.05,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.attach_money,
                                color: const Color(0xFF4CAF50),
                                size: w * 0.05,
                              );
                            },
                          ),
                        AppFonts.textPoppins(
                          context,
                          ride.paymentMethod?.toLowerCase() == 'cash'
                              ? ' Cash'
                              : ' ${ride.paymentMethod?.toUpperCase() ?? 'N/A'}',
                          w * 0.035,
                          FontWeight.w600,
                          ride.paymentMethod?.toLowerCase() == 'cash'
                              ? const Color(0xFF4CAF50)
                              : AppColors.primaryRed,
                          TextAlign.center,
                          TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                ],
              ),
              SizedBox(height: w * 0.02),
              Divider(
                color: AppColors.mediumGray.withValues(alpha: 0.4),
                thickness: w * 0.002,
                height: w * 0.1,
              ),
              if (!isCancelled) ...[
                Row(
                  children: [
                    if (ride.vehicleSubType?.image != null &&
                        ride.vehicleSubType!.image!.isNotEmpty)
                      CustomNetworkImage(
                        imageUrl:
                            '${ApiPath.imagebaseUrl}${ride.vehicleSubType!.image}',
                        height: 30,
                        width: 30,
                        errorWidget: Image.asset(
                          _getVehicleIcon(ride.vehicleType?.name ?? 'bike'),
                          height: 30,
                          width: 30,
                        ),
                      )
                    else
                      Image.asset(
                        _getVehicleIcon(ride.vehicleType?.name ?? 'bike'),
                        height: 30,
                        width: 30,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.directions_bike,
                            size: 30,
                            color: AppColors.primaryRed,
                          );
                        },
                      ),
                    SizedBox(width: w * 0.02),
                    Expanded(
                      child: AppFonts.textPoppins(
                        context,
                        _getVehicleTypeText(
                          ride.vehicleSubType?.name ??
                              ride.vehicleId?.vehicleName ??
                              ride.vehicleType?.name ??
                              'bike',
                        ),
                        w * 0.035,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: w * 0.06),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Image.asset(
                        'assets/icons/greenDot.png',
                        height: w * 0.06,
                        width: w * 0.06,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: w * 0.06,
                            width: w * 0.06,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          );
                        },
                      ),
                      Container(
                        width: w * 0.002,
                        height: w * 0.10,
                        color: AppColors.mediumGray.withValues(alpha: 0.4),
                      ),
                      Image.asset(
                        'assets/icons/redDot.png',
                        height: w * 0.06,
                        width: w * 0.06,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: w * 0.06,
                            width: w * 0.06,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(width: w * 0.04),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppFonts.textPoppins(
                          context,
                          'Pickup',
                          w * 0.032,
                          FontWeight.w600,
                          AppColors.green,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        SizedBox(height: w * 0.02),
                        AppFonts.textPoppins(
                          context,
                          ride.startLocation?.address ?? 'Not available',
                          w * 0.032,
                          FontWeight.w400,
                          AppColors.black,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                        SizedBox(height: w * 0.06),
                        AppFonts.textPoppins(
                          context,
                          'Destination',
                          w * 0.032,
                          FontWeight.w600,
                          AppColors.primaryRed,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        SizedBox(height: w * 0.02),
                        AppFonts.textPoppins(
                          context,
                          ride.endLocation?.address ?? 'Not available',
                          w * 0.032,
                          FontWeight.w400,
                          AppColors.black,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: w * 0.04),
            ],
          ),
        ),
      ),
    );
  }

  String _getVehicleIcon(String vehicleType) {
    switch (vehicleType.toLowerCase()) {
      case 'car':
        return 'assets/images/car_image.png';
      case 'auto':
        return 'assets/images/auto_image.png';
      case 'bike':
        return 'assets/images/bike_image.png';
      default:
        return 'assets/images/bike_image.png';
    }
  }

  String _getVehicleTypeText(String vehicleType) {
    switch (vehicleType.toLowerCase()) {
      case 'car':
        return 'Car';
      case 'auto':
        return 'Auto';
      case 'bike':
        return 'Bike';
      default:
        return vehicleType;
    }
  }
}
