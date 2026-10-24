import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';

import 'package:nzcu_user/screens/home_related/rental_screens/cash_screens/cash_screen.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/payment_screens/real_payment_screen.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/services/endpoint_services/order/fare_service.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/storage_helper.dart';

class RideCompleted extends StatefulWidget {
  final double? totalFare;
  final String? orderId;
  final String? driverId;
  final String? driverName;
  final String? driverImage;
  final String? vehicleModel;
  final String? vehicleNumber;
  final String? rating;

  const RideCompleted({
    super.key,
    this.totalFare,
    this.orderId,
    this.driverId,
    this.driverName,
    this.driverImage,
    this.vehicleModel,
    this.vehicleNumber,
    this.rating,
  });

  @override
  State<RideCompleted> createState() => _RideCompletedState();
}

class _RideCompletedState extends State<RideCompleted> {
  final _selectedPaymentMethod = (-1).obs;
  final _isLoading = true.obs;
  final _totalFare = Rxn<double>();
  final _waitingTimeMinutes = 0.obs;
  final _waitingCharge = 0.0.obs;
  final _promoCode = Rxn<String>();
  final _promoCodeDiscount = 0.0.obs;
  final _dueAmount = 0.0.obs;

  /// The final totalFare: API-fetched value or socket fallback.
  double? get calculatedTotalFare {
    final baseFare = _totalFare.value ?? widget.totalFare ?? 0.0;
    // Assuming backend returns totalFare already inclusive of waiting charges if any
    // We explicitly subtract promo and add due amount here for UI presentation.
    final finalFare = baseFare - _promoCodeDiscount.value + _dueAmount.value;
    return finalFare < 0 ? 0.0 : finalFare;
  }

  @override
  void initState() {
    super.initState();
    _saveState();
    _fetchFareFromApi();
  }

  void _saveState() {
    final storage = Get.find<StorageHelper>();
    storage.savePaymentPendingOrder({
      'totalFare': widget.totalFare,
      'orderId': widget.orderId,
      'driverId': widget.driverId,
      'driverName': widget.driverName,
      'driverImage': widget.driverImage,
      'vehicleModel': widget.vehicleModel,
      'vehicleNumber': widget.vehicleNumber,
      'rating': widget.rating,
    });
  }

  /// Fetch the final fare from the order details API.
  Future<void> _fetchFareFromApi() async {
    final orderId = widget.orderId;
    if (orderId == null || orderId.isEmpty) {
      TalkerService.instance.info(
        '⚠️ [RideCompleted] No orderId — using socket fare fallback',
      );
      _isLoading.value = false;
      return;
    }

    final fareData = await FareService.fetchOrderFare(orderId);
    if (mounted) {
      if (fareData != null) {
        _totalFare.value = (fareData['totalFare'] as num?)?.toDouble();
        _waitingTimeMinutes.value = fareData['waitingTimeMinutes'] as int? ?? 0;
        _waitingCharge.value =
            (fareData['waitingCharge'] as num?)?.toDouble() ?? 0.0;
        _promoCode.value = fareData['promoCode'] as String?;
        _promoCodeDiscount.value =
            (fareData['promoCodeDiscount'] as num?)?.toDouble() ?? 0.0;
        _dueAmount.value = (fareData['pendingDue'] as num?)?.toDouble() ?? 0.0;
      }
      _isLoading.value = false;
      TalkerService.instance.info(
        '💰 [RideCompleted] Final base totalFare: ${_totalFare.value}, '
        'waitingTime: ${_waitingTimeMinutes.value} min, '
        'waitingCharge: ₹${_waitingCharge.value}, '
        'promoDiscount: ₹${_promoCodeDiscount.value}, '
        'dueAmount: ₹${_dueAmount.value}',
      );
    }
  }

  void _showInfoDialog(String title, String description) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Padding(
          padding: EdgeInsets.all(Get.width * 0.05),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.info_outline, color: AppColors.primaryblue, size: 40),
              SizedBox(height: Get.height * 0.02),
              AppFonts.textPoppins(
                context,
                title,
                Get.width * 0.045,
                FontWeight.w600,
                AppColors.black,
                TextAlign.center,
                TextOverflow.visible,
              ),
              SizedBox(height: Get.height * 0.015),
              AppFonts.textPoppins(
                context,
                description,
                Get.width * 0.035,
                FontWeight.w400,
                Colors.grey.shade700,
                TextAlign.center,
                TextOverflow.visible,
              ),
              SizedBox(height: Get.height * 0.025),
              AppButtons.outlined(
                context: context,
                width: Get.width * 0.4,
                height: Get.width * 0.1,
                radius: 30,
                text: "Got it",
                onClicked: () {
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    TalkerService.instance.info(
      "RideCompleted: driverName: ${widget.driverName}",
    );
    TalkerService.instance.info(
      "RideCompleted: driverImage: ${widget.driverImage}",
    );
    TalkerService.instance.info("RideCompleted: rating: ${widget.rating}");

    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            // Top Image Section
            Image.asset(
              "assets/images/ride_completed.png",
              width: w,
              fit: BoxFit.fitWidth,
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.04,
                  vertical: h * 0.02,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Driver Info Card
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            spreadRadius: 2,
                            offset: const Offset(0, 2),
                          ),
                        ],
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      padding: EdgeInsets.all(w * 0.04),
                      child: Row(
                        children: [
                          // Avatar
                          Container(
                            width: w * 0.14,
                            height: w * 0.14,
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
                                          widget.driverImage!.startsWith('http')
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
                          SizedBox(width: w * 0.03),

                          // Name and Car
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppFonts.textPoppins(
                                  context,
                                  widget.driverName ?? "Driver",
                                  w * 0.045,
                                  FontWeight.w600,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                                AppFonts.textPoppins(
                                  context,
                                  "${widget.vehicleModel ?? ''} • ${widget.vehicleNumber ?? ''}",
                                  w * 0.035,
                                  FontWeight.w400,
                                  Colors.grey,
                                  TextAlign.start,
                                  TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),

                          // Rating
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: w * 0.02,
                              vertical: h * 0.01,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                AppFonts.textPoppins(
                                  context,
                                  (double.tryParse(widget.rating ?? "0") ?? 0.0)
                                      .toStringAsFixed(1),
                                  w * 0.035,
                                  FontWeight.w500,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.clip,
                                ),
                                SizedBox(width: w * 0.01),
                                Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: w * 0.04,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: w * 0.05),

                    // Waiting Charge + Total Fare (reactive)
                    Obx(() {
                      final isLoading = _isLoading.value;
                      final waitingCharge = _waitingCharge.value;
                      final waitingMinutes = _waitingTimeMinutes.value;
                      final promoDiscount = _promoCodeDiscount.value;
                      final promoCode = _promoCode.value;
                      final dueAmount = _dueAmount.value;
                      final fare = calculatedTotalFare;

                      return Column(
                        children: [
                          // Additional Charges / Discounts (Waiting Charge, Promo, Due Amount)
                          if (!isLoading &&
                              (waitingCharge > 0 ||
                                  promoDiscount > 0 ||
                                  dueAmount > 0))
                            Container(
                              margin: EdgeInsets.only(bottom: w * 0.03),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0F0),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFFFCDD2),
                                ),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: w * 0.04,
                                vertical: h * 0.015,
                              ),
                              child: Column(
                                children: [
                                  // Waiting Charge
                                  if (waitingCharge > 0)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.timer_outlined,
                                              color: const Color(0xFFD32F2F),
                                              size: w * 0.045,
                                            ),
                                            SizedBox(width: w * 0.02),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    AppFonts.textPoppins(
                                                      context,
                                                      "Waiting charge",
                                                      w * 0.035,
                                                      FontWeight.w500,
                                                      const Color(0xFFD32F2F),
                                                      TextAlign.start,
                                                      TextOverflow.visible,
                                                    ),
                                                    SizedBox(width: w * 0.01),
                                                    GestureDetector(
                                                      onTap: () => _showInfoDialog(
                                                        "Waiting Time",
                                                        "Driver was waiting at the pickup location and free waiting time was exceeded.\nThis charge is added to the total fare.",
                                                      ),
                                                      child: Icon(
                                                        Icons.info_outline,
                                                        size: w * 0.035,
                                                        color: const Color(
                                                          0xFFD32F2F,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                AppFonts.textPoppins(
                                                  context,
                                                  "$waitingMinutes min wait",
                                                  w * 0.03,
                                                  FontWeight.w400,
                                                  const Color(0xFFE57373),
                                                  TextAlign.start,
                                                  TextOverflow.visible,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        AppFonts.textPoppins(
                                          context,
                                          "+₹${waitingCharge.toStringAsFixed(0)}",
                                          w * 0.04,
                                          FontWeight.w600,
                                          const Color(0xFFD32F2F),
                                          TextAlign.end,
                                          TextOverflow.visible,
                                        ),
                                      ],
                                    ),

                                  // Promo Code Discount
                                  if (promoDiscount > 0) ...[
                                    if (waitingCharge > 0)
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: h * 0.01,
                                        ),
                                        child: Divider(
                                          color: const Color(0xFFFFCDD2),
                                          height: 1,
                                        ),
                                      ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.local_offer_outlined,
                                              color: Colors.green.shade700,
                                              size: w * 0.045,
                                            ),
                                            SizedBox(width: w * 0.02),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    AppFonts.textPoppins(
                                                      context,
                                                      "Promo applied",
                                                      w * 0.035,
                                                      FontWeight.w500,
                                                      Colors.green.shade700,
                                                      TextAlign.start,
                                                      TextOverflow.visible,
                                                    ),
                                                    SizedBox(width: w * 0.01),
                                                    GestureDetector(
                                                      onTap: () => _showInfoDialog(
                                                        "Promo Code",
                                                        "A promotional discount was applied to this ride.\nThis amount has been subtracted from the total fare.",
                                                      ),
                                                      child: Icon(
                                                        Icons.info_outline,
                                                        size: w * 0.035,
                                                        color: Colors
                                                            .green
                                                            .shade700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                if (promoCode != null &&
                                                    promoCode.isNotEmpty)
                                                  AppFonts.textPoppins(
                                                    context,
                                                    promoCode,
                                                    w * 0.03,
                                                    FontWeight.w400,
                                                    Colors.green.shade500,
                                                    TextAlign.start,
                                                    TextOverflow.visible,
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        AppFonts.textPoppins(
                                          context,
                                          "-₹${promoDiscount.toStringAsFixed(0)}",
                                          w * 0.04,
                                          FontWeight.w600,
                                          Colors.green.shade700,
                                          TextAlign.end,
                                          TextOverflow.visible,
                                        ),
                                      ],
                                    ),
                                  ],

                                  // Due Amount
                                  if (dueAmount > 0) ...[
                                    if (waitingCharge > 0 || promoDiscount > 0)
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: h * 0.01,
                                        ),
                                        child: Divider(
                                          color: const Color(0xFFFFCDD2),
                                          height: 1,
                                        ),
                                      ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.info_outline,
                                              color: Colors.orange.shade800,
                                              size: w * 0.045,
                                            ),
                                            SizedBox(width: w * 0.02),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    AppFonts.textPoppins(
                                                      context,
                                                      "Due amount",
                                                      w * 0.035,
                                                      FontWeight.w500,
                                                      Colors.orange.shade800,
                                                      TextAlign.start,
                                                      TextOverflow.visible,
                                                    ),
                                                    SizedBox(width: w * 0.01),
                                                    GestureDetector(
                                                      onTap: () => _showInfoDialog(
                                                        "Due Amount",
                                                        "This is an unpaid amount from a previous ride.\nThis charge is added to your current total.",
                                                      ),
                                                      child: Icon(
                                                        Icons.info_outline,
                                                        size: w * 0.035,
                                                        color: Colors
                                                            .orange
                                                            .shade800,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        AppFonts.textPoppins(
                                          context,
                                          "+₹${dueAmount.toStringAsFixed(0)}",
                                          w * 0.04,
                                          FontWeight.w600,
                                          Colors.orange.shade800,
                                          TextAlign.end,
                                          TextOverflow.visible,
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),

                          // Total Fare
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade200),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: w * 0.04,
                              vertical: h * 0.02,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                AppFonts.textPoppins(
                                  context,
                                  "Total fare",
                                  w * 0.04,
                                  FontWeight.w500,
                                  AppColors.black,
                                  TextAlign.start,
                                  TextOverflow.visible,
                                ),
                                isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : AppFonts.textPoppins(
                                        context,
                                        fare != null
                                            ? "₹${fare.toStringAsFixed(0)}"
                                            : "₹0",
                                        w * 0.045,
                                        FontWeight.w600,
                                        AppColors.black,
                                        TextAlign.start,
                                        TextOverflow.visible,
                                      ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }),

                    SizedBox(height: w * 0.06),

                    // Payment Info Text
                    Text.rich(
                      TextSpan(
                        text: "Select a payment method to pay ",
                        style: TextStyle(
                          fontSize: w * 0.04,
                          fontWeight: FontWeight.w500,
                          color: AppColors.black,
                        ),
                        children: [
                          TextSpan(
                            text: widget.driverName ?? "Driver",
                            style: TextStyle(
                              fontSize: w * 0.04,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: w * 0.04),

                    // Payment Methods Container
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          // Cash Option
                          _buildPaymentOption(
                            context,
                            w,
                            index: 0,
                            iconPath: "assets/icons/cashIcon.png",
                            label: "Cash",
                          ),
                          Divider(height: 1, color: Colors.grey.shade200),
                          // Other Option
                          _buildPaymentOption(
                            context,
                            w,
                            index: 1,
                            iconPath:
                                "assets/icons/qrIcon.png", // Assuming QR icon based on previous code
                            label:
                                "Other", // Using "Other" as generic, design says "Other" with QR icon?
                            // Actually design image shows "Other" with QR code icon maybe.
                            // Previous code used "assets/icons/qrIcon.png"
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: w * 0.05),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(
    BuildContext context,
    double w, {
    required int index,
    required String iconPath,
    required String label,
  }) {
    return Obx(() {
      final isSelected = _selectedPaymentMethod.value == index;

      return InkWell(
        onTap: () {
          _selectedPaymentMethod.value = index;
          if (index == 0) {
            CustomNavigator.push(
              context,
              CashScreen(
                driverId: widget.driverId,
                rideId: widget.orderId,
                totalFare: calculatedTotalFare,
                driverName: widget.driverName,
                driverImage: widget.driverImage,
              ),
            );
          } else if (index == 1) {
            CustomNavigator.push(
              context,
              RealPaymentScreen(
                orderId: widget.orderId,
                totalFare: calculatedTotalFare,
                driverId: widget.driverId,
                driverName: widget.driverName,
                driverImage: widget.driverImage,
              ),
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.04,
            vertical: w * 0.04,
          ),
          child: Row(
            children: [
              CustomImages.images(iconPath, w * 0.06, w * 0.06),
              SizedBox(width: w * 0.03),
              AppFonts.textPoppins(
                context,
                label,
                w * 0.042,
                FontWeight.w400,
                AppColors.black,
                TextAlign.start,
                TextOverflow.visible,
              ),
              const Spacer(),
              // Radio Circle
              Container(
                width: w * 0.055,
                height: w * 0.055,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryblue
                        : AppColors.lightGray,
                    width: 1.5,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: w * 0.03,
                          height: w * 0.03,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryblue, // Or primary color
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      );
    });
  }
}
