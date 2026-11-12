import 'package:get/get.dart';

import 'package:nzcu_driver/modals/profile_modals/review_rating_response.dart';
import 'package:nzcu_driver/services/apiservices/profile_api_services.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class ReviewAndRatingController extends GetxController {
  // Reviews API response.
  final Rx<ReviewRatingResponse?> reviewRatingResponse =
      Rx<ReviewRatingResponse?>(null);

  // Loading and error states.
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  /// Fetch reviews and ratings from API.
  Future<void> ratingsMethod() async {
    // Prevent duplicate API requests.
    if (isLoading.value) return;

    AppLogger.d('Fetching reviews...');

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final ReviewRatingResponse response =
          await ProfileApiServices.getReviewRatingData();

      AppLogger.d('API Response Success: ${response.success}');
      AppLogger.d('API Response Data Count: ${response.data?.length ?? 0}');

      if (response.success == true) {
        reviewRatingResponse.value = response;

        AppLogger.d('Reviews fetched successfully');
      } else {
        errorMessage.value = response.message ?? 'Failed to fetch reviews';

        AppLogger.d('Failed to fetch reviews: ${errorMessage.value}');

        // Show error only when no previous data is available.
        if (reviewRatingResponse.value == null) {
          CustomToast.showError(errorMessage.value);
        }
      }
    } catch (error) {
      errorMessage.value = 'An error occurred: $error';

      AppLogger.d('Review API Exception: $error');

      // Preserve existing reviews if available.
      if (reviewRatingResponse.value == null) {
        CustomToast.showError(errorMessage.value);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Get total number of reviews.
  int get totalReviews {
    return reviewRatingResponse.value?.data?.length ?? 0;
  }

  /// Calculate average rating.
  double get averageRating {
    final reviews = reviewRatingResponse.value?.data;

    if (reviews == null || reviews.isEmpty) {
      return 0.0;
    }

    double totalRating = 0.0;

    for (final review in reviews) {
      totalRating += (review.rating ?? 0).toDouble();
    }

    return totalRating / reviews.length;
  }
}
