import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/screens/home_related/bottom_nav_bar/custom_bottom_nav_bar.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/endpoint_services/rating_service.dart';
import 'package:nzcu_user/controller/active_ride_controller.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/socket/socket_controller/socket_controller.dart';

class ReviewRating extends StatefulWidget {
  final String? driverId;
  final String? rideId;
  final String? driverName;
  final String? driverImage;

  const ReviewRating({
    Key? key,
    this.driverId,
    this.rideId,
    this.driverName,
    this.driverImage,
  }) : super(key: key);

  @override
  State<ReviewRating> createState() => _ReviewRatingState();
}

class _ReviewRatingState extends State<ReviewRating> {
  double _rating = 0;
  int _selectedIndex = -1;
  bool _isLoading = false;
  final TextEditingController _commentController = TextEditingController();

  final List<Map<String, dynamic>> _feedbackOptions = [
    {
      "text": "Excellent – Smooth, safe & comfortable",
      "image": "assets/icons/encellent_icon.png",
    },
    {
      "text": "Good – Minor issues but overall fine",
      "image": "assets/icons/good_icon.png",
    },
    {
      "text": "Average – Okay but can be improved",
      "image": "assets/icons/average_icon.png",
    },
    {
      "text": "Poor – Driver/vehicle/timeliness not good",
      "image": "assets/icons/poor_icon.png",
    },
  ];

  final List<String> _experienceTypes = [
    "EXCELLENT",
    "GOOD",
    "AVERAGE",
    "POOR",
  ];

  @override
  void initState() {
    super.initState();
    _clearPendingPayment();
  }

  void _clearPendingPayment() {
    try {
      if (Get.isRegistered<StorageHelper>()) {
        Get.find<StorageHelper>().clearPaymentPendingOrder();
      }
      if (Get.isRegistered<UserSocketController>()) {
        Get.find<UserSocketController>().clearRideData();
      }
    } catch (e) {
      TalkerService.instance.info("Error clearing pending payment: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    TalkerService.instance.info(
      "ReviewRating: driverName: ${widget.driverName}",
    );
    TalkerService.instance.info(
      "ReviewRating: driverImage: ${widget.driverImage}",
    );

    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

    // Define the distinct cyan color from the screenshot
    const Color activeCyan = Color(0xFF40E0D0); // Turquoise/Cyan
    const Color lightCyan = Color(0xFFE0F7FA); // Light Cyan background

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: w * .04,
                  vertical: h * .02,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              "assets/icons/review.png",
                              width: w * .07,
                              height: w * .07,
                            ),
                            SizedBox(width: w * .02),
                            AppFonts.textPoppins(
                              context,
                              "Review & Rating",
                              w * .045,
                              FontWeight.w600,
                              AppColors.black,
                              TextAlign.start,
                              TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            // Clear active ride alert if present
                            try {
                              if (Get.isRegistered<ActiveRideController>()) {
                                Get.find<ActiveRideController>()
                                    .clearActiveRide();
                              }
                            } catch (e) {
                              TalkerService.instance.info(
                                "Error clearing active ride: $e",
                              );
                            }
                            Get.offAll(() => const CustomBottomNavBar());
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: w * .04,
                              vertical: w * .015,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.black.withOpacity(0.5),
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: AppFonts.textPoppins(
                              context,
                              "Skip",
                              w * .035,
                              FontWeight.w400,
                              AppColors.black,
                              TextAlign.center,
                              TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: h * .03),

                    // Driver Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: h * .03,
                        horizontal: w * .04,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.grey.shade100),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Driver Info Row (Avatar + Name)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: w * 0.16,
                                height: w * 0.16,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey.shade200,
                                ),
                                child: ClipOval(
                                  child:
                                      widget.driverImage != null &&
                                          widget.driverImage!.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl:
                                              widget.driverImage!.startsWith(
                                                'http',
                                              )
                                              ? widget.driverImage!
                                              : '${ApiPath.baseImageUrl}/${widget.driverImage}',
                                          fit: BoxFit.cover,
                                          errorWidget: (context, url, error) {
                                            return Image.asset(
                                              "assets/images/profileImage.png",
                                              fit: BoxFit.cover,
                                            );
                                          },
                                        )
                                      : Image.asset(
                                          "assets/images/profileImage.png",
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              SizedBox(width: w * .04),
                              AppFonts.textPoppins(
                                context,
                                widget.driverName ?? "Driver",
                                w * .05,
                                FontWeight.w600,
                                AppColors.black,
                                TextAlign.start,
                                TextOverflow.ellipsis,
                              ),
                            ],
                          ),

                          SizedBox(height: h * .025),

                          // Star Rating
                          RatingBar.builder(
                            initialRating: 0,
                            minRating: 1,
                            direction: Axis.horizontal,
                            allowHalfRating:
                                false, // Ensure integer rating as per request implies '4'
                            itemCount: 5,
                            itemSize: w * .1,
                            itemPadding: const EdgeInsets.symmetric(
                              horizontal: 6.0,
                            ),
                            itemBuilder: (context, _) => const Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                            ),
                            onRatingUpdate: (rating) {
                              setState(() {
                                _rating = rating;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: h * .03),

                    // Question 1
                    AppFonts.textPoppins(
                      context,
                      "1. How would you describe your ride experience today?",
                      w * .042,
                      FontWeight.w600,
                      AppColors.black,
                      TextAlign.start,
                      TextOverflow.visible,
                      maxLines: 2,
                    ),

                    SizedBox(height: h * .02),

                    // Feedback List
                    ...List.generate(_feedbackOptions.length, (index) {
                      bool isSelected = _selectedIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedIndex = index),
                        child: Container(
                          margin: EdgeInsets.only(bottom: h * .015),
                          padding: EdgeInsets.symmetric(
                            vertical: h * .015,
                            horizontal: w * .03,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? lightCyan : AppColors.white,
                            border: Border.all(
                              color: isSelected
                                  ? activeCyan
                                  : Colors.grey.shade300,
                              width: isSelected ? 1.5 : 1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                _feedbackOptions[index]['image'],
                                width: w * .05,
                                height: w * .05,
                              ),
                              SizedBox(width: w * .03),
                              Expanded(
                                child: AppFonts.textPoppins(
                                  context,
                                  _feedbackOptions[index]['text'],
                                  w * .035,
                                  FontWeight.w400,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.visible,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    SizedBox(height: h * .02),

                    // Question 2 (Comment)
                    Row(
                      children: [
                        Container(
                          width: w * .015,
                          height: w * .015,
                          decoration: const BoxDecoration(
                            color: AppColors.black,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: w * .02),
                        AppFonts.textPoppins(
                          context,
                          "Tell us about your experience...",
                          w * .04,
                          FontWeight.w600,
                          AppColors.black,
                          TextAlign.start,
                          TextOverflow.ellipsis,
                        ),
                      ],
                    ),

                    SizedBox(height: h * .015),

                    Container(
                      height: h * .15,
                      padding: EdgeInsets.all(w * .03),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade400),
                        color: AppColors.white,
                      ),
                      child: TextField(
                        controller: _commentController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: "Respectful and well-behaved rider.",
                          hintStyle: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                            fontFamily: 'Poppins',
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),

                    SizedBox(height: h * .03),

                    // Submit Button
                    AppButtons.solid(
                      context: context,
                      text:
                          "Submit", // Changed from "Submit Review" to match previous
                      isFullWidth: true,
                      backgroundColor: activeCyan,
                      textColor: AppColors.black,
                      onClicked: () async {
                        if (_rating <= 0) {
                          CustomSnackbar.showErrorSnackbar(
                            message: "Please provide a star rating.",
                          );
                          return;
                        }
                        if (_selectedIndex == -1) {
                          CustomSnackbar.showErrorSnackbar(
                            message: "Please select how your ride was.",
                          );
                          return;
                        }
                        if (widget.driverId == null || widget.rideId == null) {
                          CustomSnackbar.showErrorSnackbar(
                            message:
                                "Missing driver or ride ID. Cannot submit rating.",
                          );
                          return;
                        }

                        setState(() {
                          _isLoading = true;
                        });

                        final ratingService = Get.put(RatingService());

                        final success = await ratingService.addRating(
                          orderId: widget.rideId!,
                          driverId: widget.driverId!,
                          rating: _rating.toInt(),
                          experienceType: _experienceTypes[_selectedIndex],
                          experienceDescription: _commentController.text,
                        );

                        setState(() {
                          _isLoading = false;
                        });

                        if (success) {
                          // Clear active ride alert
                          try {
                            if (Get.isRegistered<ActiveRideController>()) {
                              Get.find<ActiveRideController>().completeRide();
                            }
                          } catch (e) {
                            TalkerService.instance.info(
                              "Error clearing active ride: $e",
                            );
                          }

                          Get.offAll(() => const CustomBottomNavBar());
                          CustomSnackbar.showSuccessSnackbar(
                            message: "Thank you for your feedback!",
                          );
                        } else {
                          CustomSnackbar.showErrorSnackbar(
                            message:
                                "Failed to submit rating. Please try again.",
                          );
                        }
                      },
                    ),

                    SizedBox(height: h * .02),
                  ],
                ),
              ),
              if (_isLoading)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryblue,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
