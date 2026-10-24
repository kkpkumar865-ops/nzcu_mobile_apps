

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/controller/controllers.dart';
import 'package:nzcu_user/controller/location/location_controller.dart';
import 'package:nzcu_user/screens/home_related/confirm_location_screen.dart';
import 'package:nzcu_user/screens/home_related/explore_location_screen.dart';
import 'package:nzcu_user/screens/notification_permission_screen.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/choose_ride_screen.dart';
import 'package:nzcu_user/screens/profile_related/notification_screen.dart';
import 'package:nzcu_user/controller/user_notification_controller.dart';
import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/utils/ads.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/googlemap/google_map_widget.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/form_field.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/socket/socket_service/socket_service.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/widgets/active_ride_alert_widget.dart';
import 'package:nzcu_user/controller/ride/scheduled_ride_controller.dart';

import 'package:nzcu_user/widgets/scheduled_ride_card.dart';
import 'package:nzcu_user/widgets/upcoming_scheduled_ride_alert.dart';
import 'package:nzcu_user/controller/home_controller.dart';
import 'package:nzcu_user/models/vehicle_fare_model.dart';
import 'package:nzcu_user/models/home_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Controllers controllers = Get.put(Controllers());
  // LocationController is already initialized in main/onInit, just find it
  LocationController locationController = Get.find<LocationController>();
  // Socket controller is already initialized in main, just find it
  final socketController = Get.find<UserSocketController>();
  // Scheduled ride controller - use Get.put to ensure it's initialized
  final scheduledRideController = Get.put(ScheduledRideController());

  // Active Ride Controller - Initialize HERE so it's available
  final activeRideController = Get.put(ActiveRideController());

  // Vehicle Fare Controller for Explore section dynamic data
  // final vehicleFareController = Get.put(VehicleFareController());

  // Home Controller for Dashboard Data (Priority)
  final homeController = Get.put(HomeController());

  // User Notification Controller for displaying badge count
  final userNotificationController = Get.put(UserNotificationController());

  TextEditingController currentLocationController = TextEditingController();
  List<String> cabImages = [
    "assets/images/mainbike.png",
    "assets/images/auto.png",
    "assets/images/cab.png",
    "assets/images/truck.png",
  ];
  List<String> cabName = ["Bike", "Auto", "Cab", "Truck"];

  // Location tracking variables
  GoogleMapController? _mapController;

  // Socket connection status
  bool _isSocketOnline = false;

  // Worker for location updates
  Worker? _locationWorker;

  @override
  void initState() {
    super.initState();

    // Register as observer for app lifecycle changes
    WidgetsBinding.instance.addObserver(this);

    // Print storage details at the very beginning
    TalkerService.instance.info("=" * 50);
    TalkerService.instance.info("🏠 HOME SCREEN INITIALIZED");
    TalkerService.instance.info("=" * 50);

    try {
      final storageHelper = Get.find<StorageHelper>();
      TalkerService.instance.info("✅ StorageHelper found");

      // Get token
      String? token = storageHelper.getToken();
      TalkerService.instance.info(
        "📱 Token: ${token != null && token.isNotEmpty ? '${token.substring(0, token.length > 20 ? 20 : token.length)}...' : 'NULL or EMPTY'}",
      );
      TalkerService.instance.info("📏 Token Length: ${token?.length ?? 0}");

      // Get all user details
      Map<String, dynamic> userDetails = storageHelper.getUserDetails();
      TalkerService.instance.info("👤 User Details:");
      TalkerService.instance.info(
        "   - User ID: ${userDetails['userId'] ?? 'NULL'}",
      );
      TalkerService.instance.info(
        "   - Name: ${userDetails['name'] ?? 'NULL'}",
      );
      TalkerService.instance.info(
        "   - Phone: ${userDetails['phone'] ?? 'NULL'}",
      );
      TalkerService.instance.info(
        "   - Email: ${userDetails['email'] ?? 'NULL'}",
      );

      // Check login status
      bool isLoggedIn = storageHelper.isLoggedIn();
      TalkerService.instance.info("🔐 Is Logged In: $isLoggedIn");
    } catch (e) {
      TalkerService.instance.info("❌ Error accessing StorageHelper: $e");
    }

    TalkerService.instance.info("=" * 50);

    // Ensure map is clean on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      locationController.clearDropLocation();
    });

    // Initialize socket service
    _initializeSocketService();

    // Listen to location changes to animate camera
    _locationWorker = ever(locationController.currentPosition, (
      Position? position,
    ) {
      if (position != null && mounted) {
        _animateToPosition(position);
      }
    });
  }

  /// Initialize socket service and add event listeners
  Future<void> _initializeSocketService() async {
    TalkerService.instance.info(
      '🏠 HomeScreen: Initializing socket service...',
    );

    // Add event listeners before connecting
    userSocketService.addListener('socket:connected', _onSocketConnected);
    userSocketService.addListener('socket:disconnected', _onSocketDisconnected);
    userSocketService.addListener('nearbyDrivers', _onNearbyDriversUpdate);

    // Connect to socket
    final connected = await userSocketService.connect();
    if (connected) {
      TalkerService.instance.info(
        '🏠 HomeScreen: Socket service initialized successfully',
      );
      // Set initial state based on actual connection status
      setState(() {
        _isSocketOnline = userSocketService.isConnected;
      });
      TalkerService.instance.info(
        '🏠 HomeScreen: UI status set to: ${_isSocketOnline ? "Online" : "Offline"}',
      );
    } else {
      TalkerService.instance.info(
        '🏠 HomeScreen: Failed to initialize socket service',
      );
      setState(() {
        _isSocketOnline = false;
      });
    }
  }

  /// Animate camera to position
  void _animateToPosition(Position position) {
    if (_mapController != null && mounted) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 17.0,
            bearing: position.heading, // Rotate map based on heading
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    // Unregister lifecycle observer
    WidgetsBinding.instance.removeObserver(this);

    // Cancel location worker
    _locationWorker?.dispose();

    // Clean up socket listeners when leaving home screen
    userSocketService.removeListener('socket:connected', _onSocketConnected);
    userSocketService.removeListener(
      'socket:disconnected',
      _onSocketDisconnected,
    );
    userSocketService.removeListener('nearbyDrivers', _onNearbyDriversUpdate);
    super.dispose();
  }

  /// Called when app lifecycle changes (minimize, resume, etc.)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      TalkerService.instance.info(
        '🏠 HomeScreen: App resumed - refreshing data',
      );
      _refreshDataOnResume();
    }
  }

  /// Refresh scheduled rides and current order when returning to home
  void _refreshDataOnResume() {
    // Task 1: Trigger scheduled rides API (same as reload button)
    TalkerService.instance.info(
      '📅 HomeScreen: Fetching scheduled rides on resume',
    );
    scheduledRideController.fetchScheduledRides();

    // Task 2: Trigger current ride API for backup active ride detection
    // print('🚗 HomeScreen: Fetching current order for active ride backup');
  }

  /// Unified refresh handler for both top and bottom pull-to-refresh
  Future<void> _handleRefresh() async {
    TalkerService.instance.info('🔄 HomeScreen: Manual refresh triggered');
    await Future.wait([
      scheduledRideController.fetchScheduledRides(),
      activeRideController.fetchActiveRideFromApi(),
      homeController.fetchHomeData(),
    ]);
  }

  // Socket event handlers
  void _onSocketConnected(dynamic socketId) {
    TalkerService.instance.info(
      '🏠 HomeScreen: Socket connected with ID: $socketId',
    );
    setState(() {
      _isSocketOnline = true;
    });
  }

  void _onSocketDisconnected(dynamic _) {
    TalkerService.instance.info('🏠 HomeScreen: Socket disconnected');
    setState(() {
      _isSocketOnline = false;
    });
  }

  void _onNearbyDriversUpdate(dynamic drivers) {
    // TalkerService.instance.info('🏠 HomeScreen: Nearby drivers updated: ${drivers.length} drivers');
    // You can update UI to show nearby drivers if needed
  }

  Widget _buildHeader(double w) {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.symmetric(vertical: w * .03),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                CustomImages.images("assets/images/splash3.png", w * .1, w * .1)
                    .animate()
                    .fade(duration: 1000.ms, curve: Curves.easeInOut)
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                    ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: w * .02),
                    child: Obx(() {
                      String name = "User";
                      try {
                        final userController = Get.find<UserController>();
                        final storageHelper = Get.find<StorageHelper>();

                        // Try to get from reactive UserController first
                        String? fullName = userController.user?.name;

                        // Fallback to StorageHelper if UserController is null or empty
                        if (fullName == null || fullName.trim().isEmpty) {
                          fullName = storageHelper.getUserDetails()['name'];
                        }

                        if (fullName != null && fullName.trim().isNotEmpty) {
                          name = fullName.trim();
                        }
                      } catch (e) {
                        TalkerService.instance.info(
                          "Error fetching name for header: $e",
                        );
                      }

                      return AppFonts.textPoppins(
                        context,
                        name,
                        w * .056,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              // Active Ride Alert (New Integration)
              const ActiveRideAlertWidget(),
              SizedBox(width: w * 0.03),

              // Socket status indicator
              // Container(
              //   padding: EdgeInsets.symmetric(
              //     horizontal: w * .03,
              //     vertical: w * .015,
              //   ),
              //   decoration: BoxDecoration(
              //     color: _isSocketOnline
              //         ? Colors.green.shade50
              //         : Colors.red.shade50,
              //     borderRadius: BorderRadius.circular(20),
              //     border: Border.all(
              //       color: _isSocketOnline ? Colors.green : Colors.red,
              //       width: 1,
              //     ),
              //   ),
              //   // child: Row(
              //   //   mainAxisSize: MainAxisSize.min,
              //   //   children: [
              //   //     Container(
              //   //       width: w * .02,
              //   //       height: w * .02,
              //   //       decoration: BoxDecoration(
              //   //         shape: BoxShape.circle,
              //   //         color: _isSocketOnline ? Colors.green : Colors.red,
              //   //       ),
              //   //     ),
              //   //     SizedBox(width: w * .015),
              //   //     AppFonts.textPoppins(
              //   //       context,
              //   //       _isSocketOnline ? "Online" : "Offline",
              //   //       w * .03,
              //   //       FontWeight.w500,
              //   //       _isSocketOnline
              //   //           ? Colors.green.shade700
              //   //           : Colors.red.shade700,
              //   //       TextAlign.center,
              //   //       TextOverflow.visible,
              //   //     ),
              //   //   ],
              //   // ),
              // ),
              SizedBox(width: w * .03),
              GestureDetector(
                onTap: () {
                  CustomNavigator.push(
                    context,
                    NotificationScreen(),
                    transition: TransitionType.fade,
                  );
                },
                child: Icon(
                  Icons.notifications_outlined, // More premium look
                  color: AppColors.black,
                  size: w * .075,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _showExitDialog(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              // Top section: search bar + map
              Column(
                children: [
                  Expanded(
                    flex:
                        0, // Let it take only required space since it's now scrollable
                    child: RefreshIndicator(
                      onRefresh: _handleRefresh,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          color: AppColors.white,
                          padding: EdgeInsets.symmetric(horizontal: w * .03),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Section
                              _buildHeader(w),

                              InkWell(
                                onTap: () async {
                                  // Check notification permission before ride
                                  await NotificationPermissionScreen.ensurePermission(
                                    context,
                                  );
                                  if (!mounted) return;
                                  CustomNavigator.push(
                                    context,
                                    ConfirmLocationScreen(),
                                    transition: TransitionType.slideLeft,
                                  ).then((_) {
                                    // Clear drop location and polyline when coming back to home
                                    TalkerService.instance.info(
                                      "🏠 Returning to Home: Clearing map data",
                                    );
                                    locationController.clearDropLocation();
                                  });
                                },
                                child: IgnorePointer(
                                  ignoring:
                                      true, // TextField disable but touch pass
                                  child: AppFormFields.custTextFormOther(
                                    context: context,
                                    hintText:
                                        "Your ride starts here – where to?...",
                                    controller: currentLocationController,
                                    borderRadius: 30,
                                    borderColor: Colors.transparent,
                                    filled: true,
                                    fillColor: AppColors.lightGray,
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: AppColors.black,
                                      size: w * .07,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: w * .02),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Obx(() {
                      return GoogleMapWidget(
                        padding: EdgeInsets.only(bottom: h * 0.40),
                        initialPosition:
                            locationController.currentPosition.value != null
                            ? LatLng(
                                locationController
                                    .currentPosition
                                    .value!
                                    .latitude,
                                locationController
                                    .currentPosition
                                    .value!
                                    .longitude,
                              )
                            : const LatLng(0, 0),
                        myLocationEnabled: true,
                        markers:
                            locationController.currentPosition.value != null
                            ? {
                                Marker(
                                  markerId: const MarkerId('userLocation'),
                                  position: LatLng(
                                    locationController
                                        .currentPosition
                                        .value!
                                        .latitude,
                                    locationController
                                        .currentPosition
                                        .value!
                                        .longitude,
                                  ),
                                  icon:
                                      locationController.greenMarker ??
                                      BitmapDescriptor.defaultMarkerWithHue(
                                        BitmapDescriptor.hueGreen,
                                      ),
                                  anchor: const Offset(0.5, 0.5),
                                ),
                              }
                            : {},
                        onMapCreated: (controller) {
                          _mapController = controller;
                          TalkerService.instance.info(
                            '🗺️ [HomeScreen] Map created! Position available: ${locationController.currentPosition.value != null}',
                          );
                          if (locationController.currentPosition.value !=
                              null) {
                            TalkerService.instance.info(
                              '📍 [HomeScreen] Blue dot at: (${locationController.currentPosition.value!.latitude}, ${locationController.currentPosition.value!.longitude})',
                            );
                            _animateToPosition(
                              locationController.currentPosition.value!,
                            );
                          } else {
                            TalkerService.instance.info(
                              '⚠️ [HomeScreen] No position yet — blue dot will appear when GPS locks',
                            );
                          }
                        },
                      );
                    }),
                  ),
                ],
              ),
              //? Draggable bottom sheet (white container with content)
              DraggableScrollableSheet(
                initialChildSize: 0.35, // initial visible part
                minChildSize: 0.35,
                maxChildSize: 0.83, // can expand almost full screen
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      // borderRadius: BorderRadius.vertical(
                      //   top: Radius.circular(w * 0.06),
                      // ),
                      //  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
                    ),
                    child: RefreshIndicator(
                      onRefresh: _handleRefresh,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        physics:
                            const AlwaysScrollableScrollPhysics(), // Ensure it scrolls even if content is short
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * .02,
                            vertical: w * .04,
                          ),
                          child: _buildInnerContent(w),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Show exit confirmation dialog
  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.exit_to_app, color: AppColors.primaryblue),
            SizedBox(width: 10),
            Text('Exit App', style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        content: Text(
          'Are you sure you want to exit the app?',
          style: TextStyle(color: AppColors.mediumGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'No',
              style: TextStyle(
                color: AppColors.mediumGray,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              SystemNavigator.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryblue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text('Yes'),
          ),
        ],
      ),
    );
  }

  Widget _buildInnerContent(double w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Upcoming Scheduled Ride Alert (20 mins before)
        const UpcomingScheduledRideAlert(),

        // Booking Status Section - ONLY show when there are scheduled rides (Task 3)
        Obx(() {
          // Don't show the section at all if no scheduled rides and not loading
          if (!scheduledRideController.hasScheduledRides &&
              !scheduledRideController.isLoading.value) {
            return const SizedBox.shrink();
          }
          return Column(
            children: [
              _buildBookingStatusSection(w),
              SizedBox(height: w * .04),
            ],
          );
        }),

        // RECENT PAYMENT (Moved from commented code)
        // Obx(() {
        //   if (homeController.isLoading.value) return SizedBox.shrink();
        //   if (homeController.homeData.value?.recentPayment != null) {
        //     return Column(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         AppFonts.textPoppins(
        //           context,
        //           "Booking Status",
        //           w * .04,
        //           FontWeight.w600,
        //           AppColors.black,
        //           TextAlign.start,
        //           TextOverflow.visible,
        //         ),
        //         SizedBox(height: w * .03),
        //         GestureDetector(
        //           onTap: () {},
        //           child: Container(
        //             width: double.infinity,
        //             decoration: BoxDecoration(
        //               borderRadius: BorderRadius.circular(w * .02),
        //               border: Border.all(color: AppColors.mediumGray),
        //             ),
        //             child: Column(
        //               children: [
        //                 Container(
        //                   width: double.infinity,
        //                   height: w * .12,
        //                   decoration: BoxDecoration(
        //                     borderRadius: BorderRadius.only(
        //                       bottomLeft: Radius.circular(w * .02),
        //                       bottomRight: Radius.circular(w * .02),
        //                     ),
        //                     border: Border(
        //                       top: BorderSide(color: AppColors.mediumGray),
        //                     ),
        //                     color: AppColors.mediumGray,
        //                   ),
        //                   child: Center(
        //                     child: AppFonts.textPoppins(
        //                       context,
        //                       "${homeController.homeData.value!.recentPayment!.status} • ₹${homeController.homeData.value!.recentPayment!.amount}",
        //                       w * .04,
        //                       FontWeight.w500,
        //                       AppColors.green,
        //                       TextAlign.center,
        //                       TextOverflow.visible,
        //                     ),
        //                   ),
        //                 ),
        //               ],
        //             ),
        //           ),
        //         ),
        //         SizedBox(height: w * .03),
        //       ],
        //     );
        //   }
        //   return SizedBox.shrink();
        // }),
        AppFonts.textPoppins(
          context,
          "Explore",
          w * .04,
          FontWeight.w600,
          AppColors.black,
          TextAlign.start,
          TextOverflow.visible,
        ),
        SizedBox(height: w * .03),
        Obx(() {
          final homeData = homeController.homeData.value;

          // Collect new options
          final List<VehicleType> newOptions = [];
          if (homeData?.explore != null) {
            final explore = homeData!.explore!;
            // if (explore.mini != null) newOptions.add(explore.mini!);
            // if (explore.premium != null) newOptions.add(explore.premium!);
            // if (homeData.evs != null) newOptions.add(homeData.evs!);
            if (explore.others != null) newOptions.addAll(explore.others!);
          }

          // Show loading if empty and fetching
          if (homeController.isLoading.value && newOptions.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(w * 0.05),
                child: CircularProgressIndicator(),
              ),
            );
          }

          // If empty
          if (newOptions.isEmpty) {
            return Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: w * 0.05),
              decoration: BoxDecoration(
                color: AppColors.lightGray.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.lightGray),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 40,
                    color: AppColors.mediumGray,
                  ),
                  SizedBox(height: 8),
                  AppFonts.textPoppins(
                    context,
                    "No rider is online",
                    w * .035,
                    FontWeight.w500,
                    AppColors.mediumGray,
                    TextAlign.center,
                    TextOverflow.visible,
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Display Categories from Home API
                ...newOptions.map((vehicle) {
                  return Padding(
                    padding: EdgeInsets.only(right: w * 0.05),
                    child: GestureDetector(
                      onTap: () async {
                        // Check notification permission before ride
                        await NotificationPermissionScreen.ensurePermission(
                          context,
                        );
                        if (!mounted) return;

                        TalkerService.instance.info(
                          "DEBUG: Tapped on explore vehicle: ${vehicle.name}",
                        );

                        // Create a VehicleCategory from the VehicleType
                        final VehicleCategory
                        newVehicleCategory = VehicleCategory(
                          id: vehicle.sId,
                          name: vehicle.name,
                          image: vehicle.image,
                          // Other fields like description, minBookingAmount, isActive etc. are not available
                          // in VehicleType, so they will be null in newVehicleCategory.
                          // This is acceptable as GoRentals (which eventually uses this) can handle nulls
                          // or has its own logic to fetch detailed info.
                        );

                        CustomNavigator.push(
                          context,
                          ExploreLocationScreen(
                            vehicleCategory: newVehicleCategory,
                          ),
                          transition: TransitionType.fade,
                        );
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CustomImages.network(
                            vehicle.image,
                            w * .2,
                            w * .15,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: w * .02),
                          AppFonts.textPoppins(
                            context,
                            vehicle.name ?? "",
                            w * .035,
                            FontWeight.w500,
                            AppColors.black,
                            TextAlign.center,
                            TextOverflow.visible,
                          ),
                        ],
                      ).animate().fade(duration: 800.ms).scale(),
                    ),
                  );
                }),
              ],
            ),
          );
        }),

        // Padding(
        //   padding: EdgeInsets.symmetric(vertical: w * .05),
        //   child: Ads(
        //     widget: CustomImages.images(
        //       "assets/images/adsImage.png",
        //       double.infinity,
        //       w * .3,
        //     ),
        //   ),
        // ),
        // Banners
        Obx(() {
          final apiBanners = homeController.homeData.value?.banners;

          if (apiBanners == null || apiBanners.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: w * .05),
              child: Ads(
                bannerWidgets: [
                  CustomImages.images(
                    "assets/images/adsImage.png",
                    double.infinity,
                    w * .3,
                  ),
                  CustomImages.images(
                    "assets/images/adsImage.png",
                    double.infinity,
                    w * .3,
                  ),
                ],
              ),
            );
          }

          final List<Widget> bannerWidgets = apiBanners.map((banner) {
            return CustomImages.network(
              banner.image,
              double.infinity,
              w * .3,
              fit: BoxFit.cover,
              loaderSize: w * .05,
            );
          }).toList();

          return Padding(
            padding: EdgeInsets.symmetric(vertical: w * .05),
            child: Ads(bannerWidgets: bannerWidgets),
          );
        }),

        AppFonts.textPoppins(
          context,
          "Make your next journey simple",
          w * .04,
          FontWeight.w600,
          AppColors.black,
          TextAlign.start,
          TextOverflow.visible,
        ),
        // Padding(
        //   padding: EdgeInsets.symmetric(vertical: w * .04),
        //   child: CustomImages.customCard(
        //     containerWidth: double.infinity,
        //     containerHeight: w * .32,
        //     context: context,
        //     widget1: Padding(
        //       padding: EdgeInsets.symmetric(
        //         horizontal: w * .02,
        //         //  vertical: w * .02,
        //       ),
        //       child:
        //           Row(
        //                 mainAxisAlignment: MainAxisAlignment.start,
        //                 children: [
        //                   CustomImages.images(
        //                     "assets/images/splash2.png",
        //                     w * .28,
        //                     w * .28,
        //                   ),
        //                   SizedBox(width: w * .02),
        //                   SizedBox(
        //                     width: w * .6,
        //                     //  color: Colors.red,
        //                     child: Column(
        //                       crossAxisAlignment: CrossAxisAlignment.start,
        //                       children: [

        // NEW RENTAL CARD
        Obx(() {
          if (homeController.homeData.value?.rental != null) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: w * .04),
              child: CustomImages.customCard(
                containerWidth: double.infinity,
                containerHeight: w * .32,
                context: context,
                widget1: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * .02,
                    //  vertical: w * .02,
                  ),
                  child:
                      Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(w * .02),
                                child: CustomImages.network(
                                  homeController.homeData.value!.rental!.image,
                                  w * .28,
                                  w * .28,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(width: w * .02),
                              SizedBox(
                                width: w * .6,
                                //  color: Colors.red,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(height: w * .02),
                                    // AppFonts.textPoppins(
                                    //   context,
                                    //   homeController
                                    //           .homeData
                                    //           .value!
                                    //           .rental!
                                    //           .title ??
                                    //       "Rental car",
                                    //   w * .042,
                                    //   FontWeight.w600,
                                    //   AppColors.black,
                                    //   TextAlign.start,
                                    //   TextOverflow.visible,
                                    // ),
                                    AppFonts.textPoppins(
                                      context,
                                      "Rental car",
                                      w * .042,
                                      FontWeight.w600,
                                      AppColors.black,
                                      TextAlign.start,
                                      TextOverflow.visible,
                                      maxLines: 2,
                                    ),
                                    SizedBox(height: w * .01),
                                    // AppFonts.textPoppins(
                                    //   context,
                                    //   homeController
                                    //           .homeData
                                    //           .value!
                                    //           .rental!
                                    //           .description ??
                                    //       "Choose rental options",
                                    //   w * .032,
                                    //   FontWeight.w400,
                                    //   AppColors.mediumGray,
                                    //   TextAlign.start,
                                    //   TextOverflow.ellipsis,
                                    //   maxLines: 2,
                                    // ),
                                    AppFonts.textPoppins(
                                      context,
                                      "Choose rental options from 1 hour up to 12 hours.",
                                      w * .032,
                                      FontWeight.w400,
                                      AppColors.mediumGray,
                                      TextAlign.start,
                                      TextOverflow.visible,
                                      maxLines: 3,
                                    ),
                                    SizedBox(height: w * .02),
                                    AppButtons.solid(
                                          context: context,
                                          width: w * .6,
                                          height: w * .09,
                                          text:
                                              homeController
                                                  .homeData
                                                  .value!
                                                  .rental!
                                                  .buttonText ??
                                              "Rent now",
                                          onClicked: () {
                                            CustomNavigator.push(
                                              context,
                                              RentalScreen(),
                                              transition: TransitionType.fade,
                                            );
                                          },
                                          textColor: AppColors.black,
                                          backgroundColor:
                                              AppColors.primaryblue,
                                          fontSize: w * .03,
                                        )
                                        .animate()
                                        .fade(
                                          duration: 1000.ms,
                                          curve: Curves.easeInOut,
                                        )
                                        .scale(
                                          begin: const Offset(0.95, 0.95),
                                          end: const Offset(1, 1),
                                        ),
                                    SizedBox(height: w * .01),
                                  ],
                                ),
                              ),
                            ],
                          )
                          .animate()
                          .fade(duration: 1000.ms, curve: Curves.easeInOut)
                          .scale(
                            begin: const Offset(0.95, 0.95),
                            end: const Offset(1, 1),
                          ),
                ),
              ),
            );
          }
          return SizedBox.shrink();
        }),
        SizedBox(height: w * .05),
        Stack(
          children: [
            CustomImages.images("assets/images/nzcuLogo.png", w, w * .4),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: w * .05),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomImages.images(
                      "assets/images/NzcuName.png",
                      w * .15,
                      w * .2,
                    ),
                    CustomImages.images(
                      "assets/images/nzcuCar.png",
                      w * .25,
                      w * .2,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Build the Booking Status section with scheduled rides
  Widget _buildBookingStatusSection(double w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with title and optional reload button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppFonts.textPoppins(
              context,
              "Scheduled Rides",
              w * .04,
              FontWeight.w600,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
            // Reload button - always visible
            Obx(() {
              return GestureDetector(
                onTap: scheduledRideController.isLoading.value
                    ? null
                    : () {
                        TalkerService.instance.info(
                          '📅 Reload button pressed - fetching scheduled rides',
                        );
                        scheduledRideController.fetchScheduledRides();
                      },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * 0.03,
                    vertical: w * 0.015,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryblue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(w * 0.02),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      scheduledRideController.isLoading.value
                          ? SizedBox(
                              width: w * 0.04,
                              height: w * 0.04,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryblue,
                                ),
                              ),
                            )
                          : Icon(
                              Icons.refresh,
                              size: w * 0.04,
                              color: AppColors.primaryblue,
                            ),
                      SizedBox(width: w * 0.01),
                      AppFonts.textPoppins(
                        context,
                        "Reload",
                        w * 0.03,
                        FontWeight.w500,
                        AppColors.primaryblue,
                        TextAlign.center,
                        TextOverflow.visible,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
        SizedBox(height: w * .03),

        // Content based on state
        Obx(() {
          // Loading state
          if (scheduledRideController.isLoading.value) {
            return Container(
              width: double.infinity,
              padding: EdgeInsets.all(w * 0.08),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(w * 0.03),
                border: Border.all(
                  color: AppColors.mediumGray.withOpacity(0.5),
                ),
              ),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primaryblue,
                  ),
                ),
              ),
            );
          }

          // Empty state - no scheduled rides
          if (!scheduledRideController.hasScheduledRides) {
            return Container(
              width: double.infinity,
              padding: EdgeInsets.all(w * 0.06),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(w * 0.03),
                border: Border.all(
                  color: AppColors.mediumGray.withOpacity(0.5),
                ),
                color: AppColors.lightGray.withOpacity(0.3),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.event_busy,
                    size: w * 0.12,
                    color: AppColors.mediumGray,
                  ),
                  SizedBox(height: w * 0.03),
                  AppFonts.textPoppins(
                    context,
                    "No scheduled",
                    w * 0.04,
                    FontWeight.w500,
                    AppColors.mediumGray,
                    TextAlign.center,
                    TextOverflow.visible,
                  ),
                  SizedBox(height: w * 0.02),
                  AppFonts.textPoppins(
                    context,
                    "Your scheduled rides will appear here",
                    w * 0.032,
                    FontWeight.w400,
                    AppColors.mediumGray.withOpacity(0.7),
                    TextAlign.center,
                    TextOverflow.visible,
                  ),
                ],
              ),
            );
          }

          // Display scheduled rides in horizontal scroll
          return SizedBox(
            height: w * 0.45,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: scheduledRideController.scheduledRides.length,
              itemBuilder: (context, index) {
                final ride = scheduledRideController.scheduledRides[index];
                return Padding(
                  padding: EdgeInsets.only(
                    right: w * 0.03,
                    left: index == 0 ? 0 : 0,
                  ),
                  child: SizedBox(
                    width:
                        w *
                        0.92, // Card width for horizontal scroll (increased for better readability)
                    child: ScheduledRideCard(ride: ride),
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }
}

//////////////////////////////////////////////////integration of api   ----- dont delete this will use this when data form backend is proper

// import 'package:flutter/material.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:get/get.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:nzcu_user/controller/controllers.dart';
// import 'package:nzcu_user/screens/home_related/confirm_location_screen.dart';
// import 'package:nzcu_user/screens/home_related/rental_screens/go_rentals.dart';
// import 'package:nzcu_user/screens/home_related/rental_screens/rental_screen.dart';
// import 'package:nzcu_user/utils/ads.dart';
// import 'package:nzcu_user/utils/custom_images.dart';
// import 'package:nzcu_user/utils/enums/ride_category.dart';
// import 'package:nzcu_user/utils/googlemap/google_map_widget.dart';
// import 'package:nzcu_user/utils/storage_helper.dart';
// import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
// import 'package:nzcu_user/utils/with_animations/colors.dart';
// import 'package:nzcu_user/utils/with_animations/custom_font.dart';
// import 'package:nzcu_user/utils/with_animations/form_field.dart';
// import 'package:nzcu_user/utils/with_animations/navigator.dart';
// import 'package:socket_io_client/socket_io_client.dart' as IO;
// import 'package:nzcu_user/controller/home_controller.dart';
// import 'package:nzcu_user/models/home_model.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   Controllers controllers = Get.put(Controllers());
//   HomeController homeController = Get.put(HomeController());
//   TextEditingController currentLocationController = TextEditingController();
//   List<String> cabImages = [
//     "assets/images/mainbike.png",
//     "assets/images/auto.png",
//     "assets/images/cab.png",
//     "assets/images/truck.png",
//   ];
//   List<String> cabName = ["Bike", "Auto", "Cab", "Truck"];

//   initState() {
//     super.initState();

//     // Print storage details at the very beginning
//     print("=" * 50);
//     print("🏠 HOME SCREEN INITIALIZED");
//     print("=" * 50);

//     try {
//       final storageHelper = Get.find<StorageHelper>();
//       print("✅ StorageHelper found");

//       // Get token
//       String? token = storageHelper.getToken();
//       print(
//         "📱 Token: ${token != null && token.isNotEmpty ? '${token.substring(0, token.length > 20 ? 20 : token.length)}...' : 'NULL or EMPTY'}",
//       );
//       print("📏 Token Length: ${token?.length ?? 0}");

//       // Get all user details
//       Map<String, dynamic> userDetails = storageHelper.getUserDetails();
//       print("👤 User Details:");
//       print("   - User ID: ${userDetails['userId'] ?? 'NULL'}");
//       print("   - Name: ${userDetails['name'] ?? 'NULL'}");
//       print("   - Phone: ${userDetails['phone'] ?? 'NULL'}");
//       print("   - Email: ${userDetails['email'] ?? 'NULL'}");

//       // Check login status
//       bool isLoggedIn = storageHelper.isLoggedIn();
//       print("🔐 Is Logged In: $isLoggedIn");
//     } catch (e) {
//       print("❌ Error accessing StorageHelper: $e");
//     }

//     print("=" * 50);

//     connectSocket();
//   }

//   IO.Socket? socket;
//   bool _isSocketConnected = false;

//   String _socketStatus = 'Not Connected';

//   final int _maxReconnectAttempts = 5;
//   Future<void> connectSocket() async {
//     print("🔄 Starting socket connection...");

//     try {
//       // Check if already connected
//       if (socket != null && _isSocketConnected) {
//         print('✅ Socket already connected');
//         return;
//       }

//       // Dispose existing socket
//       if (socket != null) {
//         socket!.disconnect();
//         socket!.dispose();
//       }

//       print('🔌 Connecting driver socket...');
//       // print('Driver ID: $_driverId');

//       // Get token from storage
//       print('🔍 Attempting to get StorageHelper...');
//       StorageHelper? storageHelper;
//       try {
//         storageHelper = Get.find<StorageHelper>();
//         print('✅ StorageHelper found successfully');
//       } catch (e) {
//         print('❌ Failed to find StorageHelper: $e');
//         print('⚠️ Make sure StorageHelper is initialized in main.dart');
//         return;
//       }

//       print('🔍 Attempting to get token...');
//       String _token = storageHelper.getToken() ?? "";
//       print('🔍 Token retrieved, length: ${_token.length}');

//       if (_token.isNotEmpty) {
//         print(
//           '😏😏😏😏Token: ${_token.length > 20 ? _token.substring(0, 20) : _token}...',
//         );
//       } else {
//         print('⚠️ Warning: Token is empty');
//       }

//       print('🔌 Creating socket connection...');
//       // Create socket EXACTLY like React Native
//       socket = IO.io(
//         'https://corezap.smarttechbros.com',
//         IO.OptionBuilder()
//             .setTransports(['websocket', 'polling'])
//             .enableAutoConnect()
//             .setReconnectionAttempts(_maxReconnectAttempts)
//             .setReconnectionDelay(1000)
//             .setTimeout(20000)
//             .setAuth({'token': _token})
//             .setQuery({
//               'userRole': 'User',
//               'platform': 'flutter',
//               'driverId': "",
//             })
//             .build(),
//       );

//       print('🔌 Socket created, setting up event listeners...');
//       // Setup all event listeners
//       // _setupEventListeners();

//       print('🔌 Attempting to connect socket...');
//       // Connect socket
//       socket!.connect();
//       print('✅ Socket connect() called successfully');
//     } catch (error) {
//       print('❌ Socket connection error: $error');
//       print('❌ Stack trace: ${StackTrace.current}');
//       setState(() {
//         _socketStatus = 'Connection Error';
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     double w = MediaQuery.of(context).size.width;
//     return Scaffold(
//       body: SafeArea(
//         child: Stack(
//           children: [
//             // Top section: search bar + map
//             Column(
//               children: [
//                 Container(
//                   color: AppColors.white,
//                   padding: EdgeInsets.symmetric(horizontal: w * .03),
//                   child: Column(
//                     children: [
//                       Padding(
//                         padding: EdgeInsets.symmetric(vertical: w * .03),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.start,
//                               children: [
//                                 CustomImages.images(
//                                       "assets/images/splash3.png",
//                                       w * .1,
//                                       w * .1,
//                                     )
//                                     .animate()
//                                     .fade(
//                                       duration: 1000.ms,
//                                       curve: Curves.easeInOut,
//                                     )
//                                     .scale(
//                                       begin: const Offset(0.95, 0.95),
//                                       end: const Offset(1, 1),
//                                     ),
//                                 Padding(
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: w * .02,
//                                   ),
//                                   child: AppFonts.textPoppins(
//                                     context,
//                                     "Nzcu",
//                                     w * .056,
//                                     FontWeight.w600,
//                                     AppColors.black,
//                                     TextAlign.start,
//                                     TextOverflow.ellipsis,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             Icon(
//                               Icons.notifications,
//                               color: AppColors.black,
//                               size: w * .07,
//                             ),
//                           ],
//                         ),
//                       ),
//                       InkWell(
//                         onTap: () {
//                           CustomNavigator.push(
//                             context,
//                             ConfirmLocationScreen(),
//                             transition: TransitionType.slideLeft,
//                           );
//                         },
//                         child: IgnorePointer(
//                           ignoring: true, // TextField disable but touch pass
//                           child: AppFormFields.custTextFormOther(
//                             context: context,
//                             hintText: "Your ride starts here – where to?...",
//                             controller: currentLocationController,
//                             borderRadius: 30,
//                             borderColor: Colors.transparent,
//                             filled: true,
//                             fillColor: AppColors.lightGray,
//                             prefixIcon: Icon(
//                               Icons.search,
//                               color: AppColors.black,
//                               size: w * .07,
//                             ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: w * .02),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child: GoogleMapWidget(
//                     initialPosition: LatLng(23.2599, 77.4126),
//                   ),
//                 ),
//               ],
//             ),
//             //? Draggable bottom sheet (white container with content)
//             DraggableScrollableSheet(
//               initialChildSize: 0.35, // initial visible part
//               minChildSize: 0.35,
//               maxChildSize: 0.83, // can expand almost full screen
//               builder: (context, scrollController) {
//                 return Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     // borderRadius: BorderRadius.vertical(
//                     //   top: Radius.circular(w * 0.06),
//                     // ),
//                     //  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
//                   ),
//                   child: SingleChildScrollView(
//                     controller: scrollController,
//                     physics: BouncingScrollPhysics(),
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: w * .02,
//                         vertical: w * .04,
//                       ),
//                       child: Obx(() {
//                         if (homeController.isLoading.value) {
//                           return Center(child: CircularProgressIndicator());
//                         }
//                         return _buildInnerContent(w);
//                       }),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInnerContent(double w) {
//     // Keep your current inner content exactly as it is
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (homeController.homeData.value?.recentPayment != null) ...[
//           AppFonts.textPoppins(
//             context,
//             "Booking Status",
//             w * .04,
//             FontWeight.w600,
//             AppColors.black,
//             TextAlign.start,
//             TextOverflow.visible,
//           ),
//           SizedBox(height: w * .03),
//           GestureDetector(
//             onTap: () {},
//             child: Container(
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(w * .02),
//                 border: Border.all(color: AppColors.mediumGray),
//               ),
//               child: Column(
//                 children: [
//                   Container(
//                     width: double.infinity,
//                     height: w * .12,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.only(
//                         bottomLeft: Radius.circular(w * .02),
//                         bottomRight: Radius.circular(w * .02),
//                       ),
//                       border: Border(
//                         top: BorderSide(color: AppColors.mediumGray),
//                       ),
//                       color: AppColors.mediumGray,
//                     ),
//                     child: Center(
//                       child: AppFonts.textPoppins(
//                         context,
//                         "${homeController.homeData.value!.recentPayment!.status} • ₹${homeController.homeData.value!.recentPayment!.amount}",
//                         w * .04,
//                         FontWeight.w500,
//                         AppColors.green,
//                         TextAlign.center,
//                         TextOverflow.visible,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           SizedBox(height: w * .03),
//         ],
//         AppFonts.textPoppins(
//           context,
//           "Explore",
//           w * .04,
//           FontWeight.w600,
//           AppColors.black,
//           TextAlign.start,
//           TextOverflow.visible,
//         ),
//         SizedBox(height: w * .03),
//         if (homeController.homeData.value?.explore != null) ...[
//           Builder(
//             builder: (context) {
//               final explore = homeController.homeData.value!.explore!;
//               final List<VehicleType> options = [];
//               if (explore.mini != null) options.add(explore.mini!);
//               if (explore.premium != null) options.add(explore.premium!);
//               if (homeController.homeData.value?.evs != null)
//                 options.add(homeController.homeData.value!.evs!);
//               if (explore.others != null) options.addAll(explore.others!);

//               return Wrap(
//                 spacing: w * .04,
//                 runSpacing: w * .04,
//                 children: options.map((vehicle) {
//                   return GestureDetector(
//                     onTap: () {
//                       RideCategory rideCategory = RideCategory.cab;
//                       String name = (vehicle.name ?? "").toLowerCase();

//                       if (name.contains('bike')) {
//                         rideCategory = RideCategory.bike;
//                       } else if (name.contains('auto')) {
//                         rideCategory = RideCategory.auto;
//                       } else if (name.contains('truck') ||
//                           name.contains('tampo')) {
//                         rideCategory = RideCategory.truck;
//                       }

//                       CustomNavigator.push(
//                         context,
//                         GoRentals(rideCategory: rideCategory),
//                         transition: TransitionType.fade,
//                       );
//                     },
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         CustomImages.network(
//                           vehicle.image,
//                           w * .2,
//                           w * .15,
//                           fit: BoxFit.contain,
//                         ),
//                         SizedBox(height: w * .02),
//                         AppFonts.textPoppins(
//                           context,
//                           vehicle.name ?? "",
//                           w * .035,
//                           FontWeight.w500,
//                           AppColors.black,
//                           TextAlign.center,
//                           TextOverflow.visible,
//                         ),
//                       ],
//                     ),
//                   );
//                 }).toList(),
//               );
//             },
//           ),
//         ],

//         if (homeController.homeData.value?.banners != null &&
//             homeController.homeData.value!.banners!.isNotEmpty)
//           Padding(
//             padding: EdgeInsets.symmetric(vertical: w * .05),
//             child: Ads(
//               widget: CustomImages.network(
//                 homeController.homeData.value!.banners![0].image,
//                 double.infinity,
//                 w * .3,
//                 fit: BoxFit.cover,
//               ),
//             ),
//           ),

//         AppFonts.textPoppins(
//           context,
//           "Make your next journey simple",
//           w * .04,
//           FontWeight.w600,
//           AppColors.black,
//           TextAlign.start,
//           TextOverflow.visible,
//         ),
//         if (homeController.homeData.value?.rental != null)
//           Padding(
//             padding: EdgeInsets.symmetric(vertical: w * .04),
//             child: CustomImages.customCard(
//               containerWidth: double.infinity,
//               containerHeight: w * .32,
//               context: context,
//               widget1: Padding(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: w * .02,
//                   //  vertical: w * .02,
//                 ),
//                 child:
//                     Row(
//                           mainAxisAlignment: MainAxisAlignment.start,
//                           children: [
//                             ClipRRect(
//                               borderRadius: BorderRadius.circular(w * .02),
//                               child: CustomImages.network(
//                                 homeController.homeData.value!.rental!.image,
//                                 w * .28,
//                                 w * .28,
//                                 fit: BoxFit.cover,
//                               ),
//                             ),
//                             SizedBox(width: w * .02),
//                             SizedBox(
//                               width: w * .6,
//                               //  color: Colors.red,
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   SizedBox(height: w * .02),
//                                   AppFonts.textPoppins(
//                                     context,
//                                     homeController
//                                             .homeData
//                                             .value!
//                                             .rental!
//                                             .title ??
//                                         "Rental car",
//                                     w * .042,
//                                     FontWeight.w600,
//                                     AppColors.black,
//                                     TextAlign.start,
//                                     TextOverflow.visible,
//                                   ),
//                                   SizedBox(height: w * .01),
//                                   AppFonts.textPoppins(
//                                     context,
//                                     homeController
//                                             .homeData
//                                             .value!
//                                             .rental!
//                                             .description ??
//                                         "Choose rental options",
//                                     w * .032,
//                                     FontWeight.w400,
//                                     AppColors.mediumGray,
//                                     TextAlign.start,
//                                     TextOverflow.ellipsis,
//                                     maxLines: 2,
//                                   ),
//                                   SizedBox(height: w * .02),
//                                   AppButtons.solid(
//                                         context: context,
//                                         width: w * .6,
//                                         height: w * .09,
//                                         text:
//                                             homeController
//                                                 .homeData
//                                                 .value!
//                                                 .rental!
//                                                 .buttonText ??
//                                             "Rent now",
//                                         onClicked: () {
//                                           CustomNavigator.push(
//                                             context,
//                                             RentalScreen(),
//                                             transition: TransitionType.fade,
//                                           );
//                                         },
//                                         textColor: AppColors.black,
//                                         backgroundColor: AppColors.primaryblue,
//                                         fontSize: w * .03,
//                                       )
//                                       .animate()
//                                       .fade(
//                                         duration: 1000.ms,
//                                         curve: Curves.easeInOut,
//                                       )
//                                       .scale(
//                                         begin: const Offset(0.95, 0.95),
//                                         end: const Offset(1, 1),
//                                       ),
//                                   SizedBox(height: w * .01),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         )
//                         .animate()
//                         .fade(duration: 1000.ms, curve: Curves.easeInOut)
//                         .scale(
//                           begin: const Offset(0.95, 0.95),
//                           end: const Offset(1, 1),
//                         ),
//               ),
//             ),
//           ),
//         SizedBox(height: w * .05),
//         Stack(
//           children: [
//             CustomImages.images("assets/images/nzcuLogo.png", w, w * .4),
//             Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: w * .05),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     CustomImages.images(
//                       "assets/images/NzcuName.png",
//                       w * .15,
//                       w * .2,
//                     ),
//                     CustomImages.images(
//                       "assets/images/nzcuCar.png",
//                       w * .25,
//                       w * .2,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }
