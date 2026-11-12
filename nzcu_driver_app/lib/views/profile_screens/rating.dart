import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/controllers/profile_controllers/driverid_controller.dart';
import 'package:nzcu_driver/controllers/profile_controllers/review_and_rating_controller.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class Review extends StatefulWidget {
  const Review({super.key});

  @override
  State<Review> createState() => _ReviewState();
}

class _ReviewState extends State<Review> {
  late final ReviewAndRatingController reviewAndRatingController;
  late final DriveridController driveridController;

  String driverName = '';
  String profileImage = '';

  @override
  void initState() {
    super.initState();

    reviewAndRatingController = Get.isRegistered<ReviewAndRatingController>()
        ? Get.find<ReviewAndRatingController>()
        : Get.put(ReviewAndRatingController());

    driveridController = Get.isRegistered<DriveridController>()
        ? Get.find<DriveridController>()
        : Get.put(DriveridController());

    _loadReviewData();
    _loadDriverDetails();
  }

  // Load reviews and driver details from API.
  void _loadReviewData() {
    reviewAndRatingController.ratingsMethod();
    driveridController.driverIdMethod();
  }

  // Load driver name and profile image from SharedPreferences.
  Future<void> _loadDriverDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final name = prefs.getString('driver_name') ?? '';
      final image = prefs.getString('driver_image') ?? '';

      if (!mounted) return;

      setState(() {
        driverName = name;
        profileImage = image;
      });

      AppLogger.d('Driver Name from SharedPreferences: $driverName');
      AppLogger.d('Driver Image from SharedPreferences: $profileImage');
    } catch (error, stackTrace) {
      AppLogger.e(
        'Failed to load driver details: $error',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // Get rating description.
  String getRatingText(int? rating) {
    if (rating == null || rating <= 0) return 'Poor';
    if (rating >= 4) return 'Excellent';
    if (rating >= 3) return 'Good';
    if (rating >= 2) return 'Average';
    return 'Below Average';
  }

  // Get rating color.
  Color getRatingColor(int? rating) {
    if (rating == null || rating <= 0) {
      return AppColors.mediumGray;
    }
    if (rating >= 4) return AppColors.green;
    if (rating >= 3) return Colors.blue;
    if (rating >= 2) return AppColors.yellow;
    if (rating >= 1) return Colors.orange;

    return Colors.red;
  }

  // Build driver profile image.
  Widget _buildDriverImage(double width) {
    return CircleAvatar(
      radius: width * 0.08,
      backgroundColor: Colors.grey.shade300,
      child: ClipOval(
        child: CustomNetworkImage(
          imageUrl: profileImage.isNotEmpty
              ? '${ApiPath.imagebaseUrl}$profileImage'
              : '',
          width: width * 0.16,
          height: width * 0.16,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  // Build driver rating summary.
  Widget _buildDriverSummary(double width) {
    final driver = driveridController.driveridresponse.value?.driver;

    final num rating = driver?.rating ?? 0;
    final totalRating = driver?.totalRating ?? 0;

    return Container(
      margin: EdgeInsets.only(bottom: width * 0.04),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: width * 0.04,
      ),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(width * 0.03),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Driver profile information.
          Flexible(
            child: Column(
              children: [
                _buildDriverImage(width),
                SizedBox(height: width * 0.03),
                Text(
                  driverName.isNotEmpty ? driverName : 'Driver Name',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: width * 0.05,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),

          // Driver rating information.
          Flexible(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      rating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: width * 0.045,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(width: width * 0.01),
                    Icon(Icons.star, color: Colors.amber, size: width * 0.05),
                  ],
                ),
                SizedBox(height: width * 0.01),
                Text(
                  totalRating > 0
                      ? 'Rated by $totalRating '
                            '${totalRating == 1 ? 'Customer' : 'Customers'}'
                      : 'No ratings yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: width * 0.03,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Build individual customer review.
  Widget _buildReviewCard(dynamic review, double width) {
    final String userName = review.user?.name ?? 'Customer';
    final int userRating = review.rating ?? 0;
    final String description =
        review.experienceDescription ?? 'No comment provided';
    final String userImage = review.user?.image ?? '';

    return Padding(
      padding: EdgeInsets.symmetric(vertical: width * 0.02),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.03,
          vertical: width * 0.025,
        ),
        decoration: BoxDecoration(
          color: AppColors.lightGray.withOpacity(0.2),
          borderRadius: BorderRadius.circular(width * 0.02),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer information.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: width * 0.05,
                    backgroundColor: Colors.grey.shade300,
                    child: ClipOval(
                      child: CustomNetworkImage(
                        imageUrl: userImage.isNotEmpty
                            ? '${ApiPath.imagebaseUrl}$userImage'
                            : '',
                        width: width * 0.1,
                        height: width * 0.1,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(height: width * 0.01),
                  AppFonts.textPoppins(
                    context,
                    userName,
                    width * 0.03,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.start,
                    TextOverflow.ellipsis,
                  ),
                  SizedBox(height: width * 0.005),
                  AppFonts.textPoppins(
                    context,
                    description,
                    width * 0.025,
                    FontWeight.w500,
                    AppColors.mediumGray,
                    TextAlign.start,
                    TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),

            SizedBox(width: width * 0.02),

            // Customer rating.
            SizedBox(
              width: width * 0.27,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(5, (index) {
                      return Icon(
                        Icons.star_rate_rounded,
                        color: index < userRating
                            ? Colors.amber
                            : Colors.grey.shade300,
                        size: width * 0.05,
                      );
                    }),
                  ),
                  SizedBox(height: width * 0.005),
                  AppFonts.textPoppins(
                    context,
                    getRatingText(userRating),
                    width * 0.03,
                    FontWeight.w500,
                    getRatingColor(userRating),
                    TextAlign.end,
                    TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build empty reviews view.
  Widget _buildEmptyView(double width) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: width * 0.1),
      child: Column(
        children: [
          Icon(
            Icons.reviews_outlined,
            size: width * 0.15,
            color: AppColors.mediumGray,
          ),
          SizedBox(height: width * 0.03),
          AppFonts.textPoppins(
            context,
            'No Reviews Yet',
            width * 0.045,
            FontWeight.w500,
            AppColors.black,
            TextAlign.center,
            TextOverflow.visible,
          ),
          SizedBox(height: width * 0.02),
          AppFonts.textPoppins(
            context,
            "You haven't received any reviews yet.",
            width * 0.032,
            FontWeight.w400,
            AppColors.mediumGray,
            TextAlign.center,
            TextOverflow.visible,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        titleSpacing: width * 0.035,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => CustomNavigator.pop(context),
              child: Icon(
                Icons.arrow_back,
                size: width * 0.06,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: width * 0.02),
            AppFonts.textPoppins(
              context,
              'Review & Rating',
              width * 0.042,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (reviewAndRatingController.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primaryblue),
          );
        }

        final reviews =
            reviewAndRatingController.reviewRatingResponse.value?.data;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.03,
            vertical: width * 0.03,
          ),
          child: Column(
            children: [
              _buildDriverSummary(width),
              Expanded(
                child: reviews != null && reviews.isNotEmpty
                    ? ListView.builder(
                        itemCount: reviews.length,
                        itemBuilder: (context, index) {
                          return _buildReviewCard(reviews[index], width);
                        },
                      )
                    : SingleChildScrollView(child: _buildEmptyView(width)),
              ),
            ],
          ),
        );
      }),
    );
  }
}
