import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/screens/auth_screens/login_signup_screen.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/form_field.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nzcu_user/controller/location_suggestion/location_suggestion_controller.dart';
import 'package:nzcu_user/controller/favourite_controller.dart';
import 'package:nzcu_user/models/favourite_model.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';
import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
// import 'package:indrive/screens/author_screens/get_started_screen.dart';
// import 'package:indrive/utilities/buttons.dart';
// import 'package:indrive/utilities/custom_images.dart';
// import 'package:indrive/utilities/custom_navigation/custom_navigation.dart';
// import 'package:indrive/utilities/custom_text.dart';
// import 'package:indrive/utilities/with_animations/custom_font.dart';

// import 'package:intl/intl.dart';
// import 'package:table_calendar/table_calendar.dart';

class PopupScreen {
  static DateTime _focusedDay = DateTime.now();
  static DateTime? _selectedDay;
  static TimeOfDay? _selectedTime;
  //? add to favouites popup------------------------------------
  void addToFavouritesPopup(
    BuildContext context, {
    FavouriteData? existingData,
  }) {
    double w = MediaQuery.of(context).size.width;
    TextEditingController nameController = TextEditingController();
    TextEditingController locationController = TextEditingController();
    TextEditingController coordinatesController = TextEditingController();
    TextEditingController landmarkController = TextEditingController();

    // Pre-fill data if editing
    if (existingData != null) {
      nameController.text = existingData.label ?? "";
      locationController.text = existingData.fullAddress ?? "";
      landmarkController.text = existingData.landmark ?? "";
      if (existingData.location != null &&
          existingData.location!.coordinates != null &&
          existingData.location!.coordinates!.length >= 2) {
        // coordinates are [lng, lat] from API
        // UI expects "lat, lng"
        final lat = existingData.location!.coordinates![1];
        final lng = existingData.location!.coordinates![0];
        coordinatesController.text = "$lat, $lng";
      }
    }

    final LocationSuggestionController suggestionController = Get.put(
      LocationSuggestionController(),
    );
    final FavouriteController favouriteController = Get.put(
      FavouriteController(),
    );

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.white,
          insetPadding: EdgeInsets.symmetric(horizontal: w * .04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: w * .03,
              vertical: w * .05,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppFonts.textPoppins(
                    context,
                    existingData == null ? "Add Location" : "Update Location",
                    w * .06,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.center,
                    TextOverflow.ellipsis,
                  ),
                  SizedBox(height: w * .005),
                  AppFonts.textPoppins(
                    context,
                    existingData == null
                        ? "Add a new place to make navigation easier."
                        : "Update your favourite place details.",
                    w * .029,
                    FontWeight.w400,
                    AppColors.mediumGray,
                    TextAlign.center,
                    TextOverflow.ellipsis,
                  ),
                  SizedBox(height: w * .01),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: w * .02),
                    child: AppFonts.textPoppins(
                      context,
                      "Name",
                      w * .035,
                      FontWeight.w500,
                      AppColors.black,
                      TextAlign.center,
                      TextOverflow.ellipsis,
                    ),
                  ),
                  AppFormFields.custTextFormOther(
                    context: context,
                    hintText: "e.g Home, Work",
                    controller: nameController,
                  ),
                  SizedBox(height: w * .01),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: w * .02),
                    child: AppFonts.textPoppins(
                      context,
                      "Location",
                      w * .035,
                      FontWeight.w500,
                      AppColors.black,
                      TextAlign.center,
                      TextOverflow.ellipsis,
                    ),
                  ),
                  AppFormFields.custTextFormOther(
                    context: context,
                    hintText: "Enter your loaction ",
                    controller: locationController,
                    onChanged: (val) {
                      suggestionController.onSearchChanged(val);
                    },
                  ),
                  Obx(() {
                    if (suggestionController.suggestions.isEmpty)
                      return const SizedBox();
                    return Container(
                      constraints: BoxConstraints(maxHeight: w * .5),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: suggestionController.suggestions.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final suggestion =
                              suggestionController.suggestions[index];
                          return ListTile(
                            title: Text(
                              suggestion['description'],
                              style: GoogleFonts.poppins(
                                fontSize: w * .035,
                                fontWeight: FontWeight.w400,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            onTap: () {
                              suggestionController.selectSuggestion(
                                suggestion,
                                (address, lat, lng) {
                                  locationController.text = address;
                                  coordinatesController.text = "$lat, $lng";
                                },
                              );
                            },
                          );
                        },
                      ),
                    );
                  }),
                  SizedBox(height: w * .01),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: w * .02),
                    child: AppFonts.textPoppins(
                      context,
                      "Landmark",
                      w * .035,
                      FontWeight.w500,
                      AppColors.black,
                      TextAlign.center,
                      TextOverflow.ellipsis,
                    ),
                  ),
                  AppFormFields.custTextFormOther(
                    context: context,
                    hintText: "Near Central Mall",
                    controller: landmarkController,
                  ),
                  // SizedBox(height: w * .01),
                  // Padding(
                  //   padding: EdgeInsets.symmetric(vertical: w * .02),
                  //   child: AppFonts.textPoppins(
                  //     context,
                  //     "Coordinates",
                  //     w * .035,
                  //     FontWeight.w500,
                  //     AppColors.black,
                  //     TextAlign.center,
                  //     TextOverflow.ellipsis,
                  //   ),
                  // ),
                  // AppFormFields.custTextFormOther(
                  //   context: context,
                  //   hintText: "Latitude, Longitude",
                  //   controller: coordinatesController,
                  //   readOnly: true,
                  //   hintColor: AppColors.mediumGray,
                  // ),
                  SizedBox(height: w * .05),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButtons.solid(
                            context: context,
                            width: w * .33,
                            text: "Cancel",
                            height: w * .12,
                            backgroundColor: AppColors.lightGray,

                            onClicked: () {
                              CustomNavigator.pop(context);
                            },
                            textColor: AppColors.mediumGray,
                          )
                          .animate()
                          .fade(duration: 1000.ms, curve: Curves.easeInOut)
                          .scale(
                            begin: const Offset(0.95, 0.95),
                            end: const Offset(1, 1),
                          ),
                      SizedBox(width: w * .03),
                      AppButtons.solid(
                            context: context,
                            width: w * .33,
                            text: existingData == null ? "Save" : "Update",
                            height: w * .12,
                            onClicked: () async {
                              TalkerService.instance.info(
                                "Save/Update Favourite Location:",
                              );
                              TalkerService.instance.info(
                                "Name: ${nameController.text}",
                              );
                              TalkerService.instance.info(
                                "Location: ${locationController.text}",
                              );
                              TalkerService.instance.info(
                                "Coordinates: ${coordinatesController.text}",
                              );

                              if (coordinatesController.text.isNotEmpty) {
                                final List<double> coords =
                                    coordinatesController.text
                                        .split(', ')
                                        .map(double.parse)
                                        .toList();
                                final double lat = coords[0];
                                final double lng = coords[1];

                                final favData = {
                                  "label": nameController.text,
                                  "fullAddress": locationController.text,
                                  "location": {
                                    "type": "Point",
                                    "coordinates": [lng, lat],
                                  },
                                  "landmark": landmarkController.text,
                                };
                                TalkerService.instance.info("Formatted Data: $favData");

                                bool success;
                                if (existingData != null &&
                                    existingData.sId != null) {
                                  success = await favouriteController
                                      .updateFavourite(
                                        existingData.sId!,
                                        favData,
                                      );
                                } else {
                                  success = await favouriteController
                                      .addFavourite(favData);
                                }

                                if (success) {
                                  CustomNavigator.pop(context);
                                }
                              } else {
                                // Handle case where coordinates are missing/user manually typed address
                                // For now, we rely on suggestion selection.
                              }
                            },
                            textColor: AppColors.black,
                          )
                          .animate()
                          .fade(duration: 1000.ms, curve: Curves.easeInOut)
                          .scale(
                            begin: const Offset(0.95, 0.95),
                            end: const Offset(1, 1),
                          ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  // static void calendarForSecheduleRide(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       return Dialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(16),
  //         ),
  //         child: StatefulBuilder(
  //           builder: (context, setState) {
  //             return Stack(
  //               children: [
  //                 Padding(
  //                   padding: const EdgeInsets.all(16.0),
  //                   child: Column(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: [
  //                       const SizedBox(height: 40),

  //                       // Calendar
  //                       TableCalendar(
  //                         firstDay: DateTime.utc(2020, 1, 1),
  //                         lastDay: DateTime.utc(2030, 12, 31),
  //                         focusedDay: _focusedDay,
  //                         selectedDayPredicate: (day) {
  //                           return isSameDay(_selectedDay, day);
  //                         },
  //                         onDaySelected: (selectedDay, focusedDay) {
  //                           setState(() {
  //                             _selectedDay = selectedDay;
  //                             _focusedDay = focusedDay;
  //                           });
  //                         },
  //                       ),

  //                       const SizedBox(height: 20),

  //                       // Time Picker
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.center,
  //                         children: [
  //                           Text(
  //                             _selectedTime == null
  //                                 ? "No time selected"
  //                                 : "Time: ${_selectedTime!.format(context)}",
  //                           ),
  //                           const SizedBox(width: 10),
  //                           ElevatedButton(
  //                             onPressed: () async {
  //                               final pickedTime = await showTimePicker(
  //                                 context: context,
  //                                 initialTime: TimeOfDay.now(),
  //                               );
  //                               if (pickedTime != null) {
  //                                 setState(() {
  //                                   _selectedTime = pickedTime;
  //                                 });
  //                               }
  //                             },
  //                             child: const Text("Pick Time"),
  //                           ),
  //                         ],
  //                       ),

  //                       const SizedBox(height: 20),

  //                       // Bottom buttons
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.end,
  //                         children: [
  //                           TextButton(
  //                             onPressed: () {
  //                               Navigator.pop(context);
  //                             },
  //                             child: const Text("Cancel"),
  //                           ),
  //                           ElevatedButton(
  //                             onPressed: () {
  //                               if (_selectedDay != null &&
  //                                   _selectedTime != null) {
  //                                 Navigator.pop(context);
  //                               } else {
  //                                 ScaffoldMessenger.of(context).showSnackBar(
  //                                   const SnackBar(
  //                                     content: Text(
  //                                       "Please select both date and time",
  //                                     ),
  //                                   ),
  //                                 );
  //                               }
  //                             },
  //                             child: const Text("Book Cab"),
  //                           ),
  //                         ],
  //                       ),
  //                     ],
  //                   ),
  //                 ),

  //                 Positioned(
  //                   right: 0,
  //                   top: 0,
  //                   child: IconButton(
  //                     icon: const Icon(Icons.close),
  //                     onPressed: () {
  //                       Navigator.pop(context);
  //                     },
  //                   ),
  //                 ),
  //               ],
  //             );
  //           },
  //         ),
  //       );
  //     },
  //   );
  // }
  //?----------------
  //? add money successfully popup-------------uncomment this
  // void addMoneySuccessfully(BuildContext context) {
  //   double w = MediaQuery.of(context).size.width;
  //   showDialog(
  //     context: context,
  //     builder: (context) {
  //       return Dialog(
  //         backgroundColor: ColorsList.scaffoldColor,
  //         insetPadding: EdgeInsets.symmetric(horizontal: w * .03),
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(12),
  //         ),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           crossAxisAlignment: CrossAxisAlignment.center,
  //           children: [
  //             SizedBox(height: w * .1),
  //             CustomImages.images("assets/images/addMoney.png", w * .7, w * .7),
  //             CustomText(
  //               text: "Add Successfully",
  //               textColor: ColorsList.titleTextColor,
  //               textFontSize: w * .06,
  //               textFontWeight: FontWeight.w500,
  //             ),
  //             CustomText(
  //               text: "Your money has been add successfully",
  //               textColor: ColorsList.subtitleTextColor,
  //               textFontSize: w * .04,
  //               textFontWeight: FontWeight.w400,
  //             ),
  //             Padding(
  //               padding: EdgeInsets.symmetric(vertical: w * .06),
  //               child: Row(
  //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 children: [
  //                   CustomText(
  //                     text: "Amount",
  //                     textColor: ColorsList.subtitleTextColor,
  //                     textFontSize: w * .038,
  //                     textFontWeight: FontWeight.w400,
  //                   ),
  //                   SizedBox(width: w * .02),

  //                   CustomText(
  //                     text: "₹50",
  //                     textColor: ColorsList.titleTextColor,
  //                     textFontSize: w * .05,
  //                     textFontWeight: FontWeight.bold,
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             SizedBox(height: w * .1),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  //? logout------------------------------------
  void logout(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: AppColors.white,
          insetPadding: EdgeInsets.symmetric(horizontal: w * .05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: w * .05),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * .2,
                  vertical: w * .02,
                ),
                child: CustomImages.images(
                  "assets/images/logout11.png",
                  w * .45,
                  w * .45,
                ),
              ),
              AppFonts.textPoppins(
                context,
                "Logout",
                w * .055,
                FontWeight.w500,
                AppColors.black,
                TextAlign.center,
                TextOverflow.ellipsis,
              ),
              SizedBox(height: w * .01),
              AppFonts.textPoppins(
                context,
                "Are you sure you want to logout?",
                w * .035,
                FontWeight.w400,
                AppColors.mediumGray,
                TextAlign.center,
                TextOverflow.ellipsis,
              ),

              SizedBox(height: w * .05),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * .05,
                  //  vertical: w * .05,
                ),
                child:
                    AppButtons.solid(
                          context: context,
                          width: w,
                          text: "Logout",
                            onClicked: () async {
                              // Delete FavouriteController to clear old user's favorite data
                              if (Get.isRegistered<FavouriteController>()) {
                                Get.delete<FavouriteController>();
                              }
                              // Clear ActiveRideController state if registered
                              if (Get.isRegistered<ActiveRideController>()) {
                                Get.find<ActiveRideController>().clearActiveRide();
                              }
                              // Disconnect and reset socket data for old user
                              if (Get.isRegistered<UserSocketController>()) {
                                final socketCtrl =
                                    Get.find<UserSocketController>();
                                socketCtrl.disconnect();
                              }
                              // Reset user data
                              if (Get.isRegistered<UserController>()) {
                                Get.find<UserController>().clearUser();
                              }
                              final storage = Get.find<StorageHelper>();
                              await storage.clearSession();
                              Get.offAll(() => const LoginSignupScreen());
                            },
                          textColor: AppColors.black,
                        )
                        .animate()
                        .fade(duration: 1000.ms, curve: Curves.easeInOut)
                        .scale(
                          begin: const Offset(0.95, 0.95),
                          end: const Offset(1, 1),
                        ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * .05,
                  vertical: w * .01,
                ),
                child:
                    AppButtons.solid(
                          context: context,
                          width: w,
                          text: "Cancel",
                          backgroundColor: Colors.transparent,
                          onClicked: () {
                            CustomNavigator.pop(context);
                          },
                          textColor: AppColors.black,
                        )
                        .animate()
                        .fade(duration: 1000.ms, curve: Curves.easeInOut)
                        .scale(
                          begin: const Offset(0.95, 0.95),
                          end: const Offset(1, 1),
                        ),
              ),
              SizedBox(height: w * .05),
            ],
          ),
        );
      },
    );
  }
  //? calander----------

  //?----------------------------

  //   static void calendarForSecheduleRide(BuildContext context) {
  //     showDialog(
  //       context: context,
  //       barrierDismissible: true,
  //       builder: (BuildContext context) {
  //         return CalendarPopupDialog();
  //       },
  //     );
  //   }
  // }

  // Single popup widget - no extra classes
  // class CalendarPopupDialog extends StatefulWidget {
  //   @override
  //   _CalendarPopupDialogState createState() => _CalendarPopupDialogState();
  // }

  // class _CalendarPopupDialogState extends State<CalendarPopupDialog>
  //     with TickerProviderStateMixin {
  //   DateTime selectedDate = DateTime(2025, 8, 16);
  //   TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 32);
  //   late AnimationController _controller;
  //   late Animation<double> _scaleAnimation;
  //   late Animation<double> _fadeAnimation;

  //   @override
  //   void initState() {
  //     super.initState();
  //     _controller = AnimationController(
  //       duration: const Duration(milliseconds: 200),
  //       vsync: this,
  //     );
  //     _scaleAnimation = Tween<double>(
  //       begin: 0.7,
  //       end: 1.0,
  //     ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  //     _fadeAnimation = Tween<double>(
  //       begin: 0.0,
  //       end: 1.0,
  //     ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
  //     _controller.forward();
  //   }

  //   @override
  //   void dispose() {
  //     _controller.dispose();
  //     super.dispose();
  //   }

  //   @override
  //   Widget build(BuildContext context) {
  //     final screenWidth = MediaQuery.of(context).size.width;
  //     final screenHeight = MediaQuery.of(context).size.height;

  //     return AnimatedBuilder(
  //       animation: _controller,
  //       builder: (context, child) {
  //         return FadeTransition(
  //           opacity: _fadeAnimation,
  //           child: ScaleTransition(
  //             scale: _scaleAnimation,
  //             child: Center(
  //               child: Material(
  //                 color: Colors.transparent,
  //                 child: Container(
  //                   width: screenWidth * 0.9,
  //                   height: screenHeight * 0.75,
  //                   decoration: BoxDecoration(
  //                     color: Colors.white,
  //                     borderRadius: BorderRadius.circular(screenWidth * 0.04),
  //                     boxShadow: [
  //                       BoxShadow(
  //                         color: Colors.black.withOpacity(0.2),
  //                         blurRadius: 20,
  //                         spreadRadius: 5,
  //                       ),
  //                     ],
  //                   ),
  //                   child: Column(
  //                     children: [
  //                       // Header with close button
  //                       Padding(
  //                         padding: EdgeInsets.fromLTRB(
  //                           screenWidth * 0.05,
  //                           screenWidth * 0.05,
  //                           screenWidth * 0.05,
  //                           screenWidth * 0.02,
  //                         ),
  //                         child: Row(
  //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                           children: [
  //                             Text(
  //                               'August 2025',
  //                               style: TextStyle(
  //                                 fontSize: screenWidth * 0.05,
  //                                 fontWeight: FontWeight.w600,
  //                                 color: Color(0xFF333333),
  //                               ),
  //                             ),
  //                             GestureDetector(
  //                               onTap: () => Navigator.pop(context),
  //                               child: Container(
  //                                 padding: EdgeInsets.all(screenWidth * 0.02),
  //                                 decoration: BoxDecoration(
  //                                   color: ColorsList.mainAppColor,
  //                                   borderRadius: BorderRadius.circular(
  //                                     screenWidth * 0.02,
  //                                   ),
  //                                 ),
  //                                 child: Icon(
  //                                   Icons.close,
  //                                   color: Color(0xFF666666),
  //                                   size: screenWidth * 0.05,
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),

  //                       // Date Section
  //                       Expanded(
  //                         flex: 2,
  //                         child: Container(
  //                           margin: EdgeInsets.symmetric(
  //                             horizontal: screenWidth * 0.05,
  //                           ),
  //                           padding: EdgeInsets.all(screenWidth * 0.03),
  //                           decoration: BoxDecoration(
  //                             color: Colors.white,
  //                             border: Border(
  //                               bottom: BorderSide(color: Color(0xFFE5E5E5)),
  //                             ),
  //                           ),
  //                           child: Column(
  //                             crossAxisAlignment: CrossAxisAlignment.start,
  //                             children: [
  //                               // Date Label
  //                               Padding(
  //                                 padding: EdgeInsets.only(
  //                                   bottom: screenWidth * 0.02,
  //                                 ),
  //                                 child: Text(
  //                                   'Date',
  //                                   style: TextStyle(
  //                                     fontSize: screenWidth * 0.035,
  //                                     color: Color(0xFF666666),
  //                                   ),
  //                                 ),
  //                               ),

  //                               // Calendar Navigation
  //                               Row(
  //                                 mainAxisAlignment:
  //                                     MainAxisAlignment.spaceBetween,
  //                                 children: [
  //                                   GestureDetector(
  //                                     onTap: _previousMonth,
  //                                     child: Container(
  //                                       padding: EdgeInsets.all(
  //                                         screenWidth * 0.02,
  //                                       ),
  //                                       decoration: BoxDecoration(
  //                                         color: ColorsList.mainAppColor,
  //                                         borderRadius: BorderRadius.circular(
  //                                           screenWidth * 0.02,
  //                                         ),
  //                                       ),
  //                                       child: Icon(
  //                                         Icons.chevron_left,
  //                                         color: ColorsList.mainAppColor,
  //                                         size: screenWidth * 0.05,
  //                                       ),
  //                                     ),
  //                                   ),
  //                                   Expanded(
  //                                     child: Center(
  //                                       child: Text(
  //                                         DateFormat(
  //                                           'MMMM yyyy',
  //                                         ).format(selectedDate),
  //                                         style: TextStyle(
  //                                           fontSize: screenWidth * 0.045,
  //                                           fontWeight: FontWeight.w500,
  //                                           color: Color(0xFF333333),
  //                                         ),
  //                                       ),
  //                                     ),
  //                                   ),
  //                                   GestureDetector(
  //                                     onTap: _nextMonth,
  //                                     child: Container(
  //                                       padding: EdgeInsets.all(
  //                                         screenWidth * 0.02,
  //                                       ),
  //                                       decoration: BoxDecoration(
  //                                         color: ColorsList.mainAppColor,
  //                                         borderRadius: BorderRadius.circular(
  //                                           screenWidth * 0.02,
  //                                         ),
  //                                       ),
  //                                       child: Icon(
  //                                         Icons.chevron_right,
  //                                         color: ColorsList.mainAppColor,
  //                                         size: screenWidth * 0.05,
  //                                       ),
  //                                     ),
  //                                   ),
  //                                 ],
  //                               ),

  //                               SizedBox(height: screenWidth * 0.03),

  //                               // Weekday Headers
  //                               Row(
  //                                 children: [
  //                                   Expanded(child: _buildDayHeader('S')),
  //                                   Expanded(child: _buildDayHeader('M')),
  //                                   Expanded(child: _buildDayHeader('T')),
  //                                   Expanded(child: _buildDayHeader('W')),
  //                                   Expanded(child: _buildDayHeader('T')),
  //                                   Expanded(child: _buildDayHeader('F')),
  //                                   Expanded(child: _buildDayHeader('S')),
  //                                 ],
  //                               ),

  //                               SizedBox(height: screenWidth * 0.02),

  //                               // Calendar Grid
  //                               Expanded(
  //                                 child: GridView.builder(
  //                                   physics: NeverScrollableScrollPhysics(),
  //                                   gridDelegate:
  //                                       SliverGridDelegateWithFixedCrossAxisCount(
  //                                         crossAxisCount: 7,
  //                                         childAspectRatio: 1,
  //                                         crossAxisSpacing: screenWidth * 0.008,
  //                                         mainAxisSpacing: screenWidth * 0.008,
  //                                       ),
  //                                   itemCount: _getDaysInMonth().length,
  //                                   itemBuilder: (context, index) {
  //                                     final dayInfo = _getDaysInMonth()[index];
  //                                     final isSelected =
  //                                         dayInfo['date'] == selectedDate;
  //                                     final isToday = dayInfo['isToday'] as bool;
  //                                     final isOtherMonth =
  //                                         dayInfo['month'] != selectedDate.month;

  //                                     return GestureDetector(
  //                                       onTap: isOtherMonth
  //                                           ? null
  //                                           : () => _selectDate(dayInfo['date']),
  //                                       child: Container(
  //                                         decoration: BoxDecoration(
  //                                           color: isSelected
  //                                               ? ColorsList.mainAppColor
  //                                               : (isToday
  //                                                     ? Color(0xFFE3F2FD)
  //                                                     : Colors.transparent),
  //                                           borderRadius: BorderRadius.circular(
  //                                             screenWidth * 0.015,
  //                                           ),
  //                                         ),
  //                                         child: Center(
  //                                           child: Text(
  //                                             dayInfo['day'].toString(),
  //                                             style: TextStyle(
  //                                               fontSize: screenWidth * 0.035,
  //                                               color: isSelected
  //                                                   ? Colors.white
  //                                                   : (isToday
  //                                                         ? ColorsList
  //                                                               .mainAppColor
  //                                                         : (isOtherMonth
  //                                                               ? Color(
  //                                                                   0xFFDDDDDD,
  //                                                                 )
  //                                                               : Color(
  //                                                                   0xFF333333,
  //                                                                 ))),
  //                                               fontWeight: isSelected || isToday
  //                                                   ? FontWeight.w500
  //                                                   : FontWeight.normal,
  //                                             ),
  //                                           ),
  //                                         ),
  //                                       ),
  //                                     );
  //                                   },
  //                                 ),
  //                               ),
  //                             ],
  //                           ),
  //                         ),
  //                       ),

  //                       // Time Section
  //                       Container(
  //                         margin: EdgeInsets.symmetric(
  //                           horizontal: screenWidth * 0.05,
  //                         ),
  //                         padding: EdgeInsets.all(screenWidth * 0.03),
  //                         decoration: BoxDecoration(
  //                           color: Colors.white,
  //                           border: Border(
  //                             bottom: BorderSide(color: Color(0xFFE5E5E5)),
  //                           ),
  //                         ),
  //                         child: Column(
  //                           crossAxisAlignment: CrossAxisAlignment.start,
  //                           children: [
  //                             // Time Label
  //                             Padding(
  //                               padding: EdgeInsets.only(
  //                                 bottom: screenWidth * 0.02,
  //                               ),
  //                               child: Text(
  //                                 'Time',
  //                                 style: TextStyle(
  //                                   fontSize: screenWidth * 0.035,
  //                                   color: Color(0xFF666666),
  //                                 ),
  //                               ),
  //                             ),

  //                             // Time Picker Field
  //                             GestureDetector(
  //                               onTap: () => _showTimePicker(context),
  //                               child: Container(
  //                                 padding: EdgeInsets.symmetric(
  //                                   vertical: screenWidth * 0.03,
  //                                   horizontal: screenWidth * 0.04,
  //                                 ),
  //                                 decoration: BoxDecoration(
  //                                   border: Border.all(color: Color(0xFFE5E5E5)),
  //                                   borderRadius: BorderRadius.circular(
  //                                     screenWidth * 0.02,
  //                                   ),
  //                                 ),
  //                                 child: Row(
  //                                   mainAxisAlignment:
  //                                       MainAxisAlignment.spaceBetween,
  //                                   children: [
  //                                     Text(
  //                                       _formatTime(selectedTime),
  //                                       style: TextStyle(
  //                                         fontSize: screenWidth * 0.04,
  //                                         fontWeight: FontWeight.w500,
  //                                         color: Color(0xFF333333),
  //                                       ),
  //                                     ),
  //                                     Icon(
  //                                       Icons.arrow_drop_down,
  //                                       color: Color(0xFF666666),
  //                                     ),
  //                                   ],
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),

  //                       SizedBox(height: screenWidth * 0.04),

  //                       // Cab Selection
  //                       Padding(
  //                         padding: EdgeInsets.symmetric(
  //                           horizontal: screenWidth * 0.05,
  //                         ),
  //                         child: Row(
  //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                           children: [
  //                             Row(
  //                               children: [
  //                                 Container(
  //                                   padding: EdgeInsets.all(screenWidth * 0.015),
  //                                   decoration: BoxDecoration(
  //                                     color: ColorsList.mainAppColor,
  //                                     borderRadius: BorderRadius.circular(
  //                                       screenWidth * 0.015,
  //                                     ),
  //                                   ),
  //                                   child: Icon(
  //                                     Icons.local_taxi,
  //                                     color: ColorsList.mainAppColor,
  //                                     size: screenWidth * 0.045,
  //                                   ),
  //                                 ),
  //                                 SizedBox(width: screenWidth * 0.03),
  //                                 Text(
  //                                   'Premium Cab',
  //                                   style: TextStyle(
  //                                     fontSize: screenWidth * 0.04,
  //                                     fontWeight: FontWeight.w600,
  //                                     color: Color(0xFF333333),
  //                                   ),
  //                                 ),
  //                               ],
  //                             ),
  //                             Text(
  //                               '₹101',
  //                               style: TextStyle(
  //                                 fontSize: screenWidth * 0.045,
  //                                 fontWeight: FontWeight.w600,
  //                                 color: ColorsList.mainAppColor,
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                       ),

  //                       SizedBox(height: screenWidth * 0.04),

  //                       // Submit Button
  //                       Padding(
  //                         padding: EdgeInsets.all(screenWidth * 0.05),
  //                         child: GestureDetector(
  //                           onTap: () => _confirmBooking(context),
  //                           child: Container(
  //                             width: double.infinity,
  //                             height: screenWidth * 0.12,
  //                             decoration: BoxDecoration(
  //                               color: ColorsList.mainAppColor,
  //                               borderRadius: BorderRadius.circular(
  //                                 screenWidth * 0.02,
  //                               ),
  //                             ),
  //                             child: Center(
  //                               child: Text(
  //                                 'Submit',
  //                                 style: TextStyle(
  //                                   fontSize: screenWidth * 0.045,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: Colors.white,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ),
  //                       ),

  //                       SizedBox(height: screenWidth * 0.02),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         );
  //       },
  //     );
  //   }

  //   Widget _buildDayHeader(String day) {
  //     return Container(
  //       padding: EdgeInsets.symmetric(vertical: 4),
  //       child: Center(
  //         child: Text(
  //           day,
  //           style: TextStyle(
  //             fontSize: MediaQuery.of(context).size.width * 0.03,
  //             color: Color(0xFF999999),
  //             fontWeight: FontWeight.w500,
  //           ),
  //         ),
  //       ),
  //     );
  //   }

  //   List<Map<String, dynamic>> _getDaysInMonth() {
  //     final firstDay = DateTime(selectedDate.year, selectedDate.month, 1);
  //     final lastDay = DateTime(selectedDate.year, selectedDate.month + 1, 0);
  //     final firstDayOfWeek = firstDay.subtract(
  //       Duration(days: firstDay.weekday % 7),
  //     );

  //     List<Map<String, dynamic>> days = [];
  //     DateTime current = firstDayOfWeek;

  //     while (current.isBefore(lastDay.add(Duration(days: 7)))) {
  //       days.add({
  //         'day': current.day,
  //         'month': current.month,
  //         'year': current.year,
  //         'date': current,
  //         'isToday': _isToday(current),
  //       });
  //       current = current.add(Duration(days: 1));
  //     }

  //     return days.take(42).toList();
  //   }

  //   bool _isToday(DateTime date) {
  //     final now = DateTime.now();
  //     return date.year == now.year &&
  //         date.month == now.month &&
  //         date.day == now.day;
  //   }

  //   void _selectDate(DateTime date) {
  //     setState(() {
  //       selectedDate = date;
  //     });
  //   }

  //   void _previousMonth() {
  //     setState(() {
  //       selectedDate = DateTime(selectedDate.year, selectedDate.month - 1, 1);
  //     });
  //   }

  //   void _nextMonth() {
  //     setState(() {
  //       selectedDate = DateTime(selectedDate.year, selectedDate.month + 1, 1);
  //     });
  //   }

  //   Future<void> _showTimePicker(BuildContext context) async {
  //     final TimeOfDay? picked = await showTimePicker(
  //       context: context,
  //       initialTime: selectedTime,
  //       builder: (context, child) {
  //         return Theme(
  //           data: Theme.of(context).copyWith(
  //             colorScheme: ColorScheme.light(
  //               primary: ColorsList.mainAppColor,
  //               onPrimary: Colors.white,
  //               onSurface: Color(0xFF333333),
  //             ),
  //           ),
  //           child: child!,
  //         );
  //       },
  //     );
  //     if (picked != null && picked != selectedTime) {
  //       setState(() {
  //         selectedTime = picked;
  //       });
  //     }
  //   }

  //   void _confirmBooking(BuildContext context) {
  //     Navigator.pop(context);
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           'Booking confirmed for ${DateFormat('MMM dd').format(selectedDate)} at ${_formatTime(selectedTime)}',
  //         ),
  //         backgroundColor: Color(0xFF4CAF50),
  //       ),
  //     );
  //   }

  //   String _formatTime(TimeOfDay time) {
  //     final now = DateTime.now();
  //     final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
  //     return DateFormat('hh:mm a').format(dt);
  //   }
}
