import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/user_controller.dart';

import 'package:nzcu_user/services/api_path.dart';
import 'package:nzcu_user/models/ride_model.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/invoice_helper.dart';
import 'package:nzcu_user/screens/rides_s_related/invoice_pdf_viewer.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

class RideInDetail extends StatefulWidget {
  final RideModel? ride;
  const RideInDetail({super.key, this.ride});

  @override
  State<RideInDetail> createState() => _RideInDetailState();
}

class _RideInDetailState extends State<RideInDetail> {
  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    // Data Extraction & Formatting
    final driverName =
        widget.ride?.driverId != null && widget.ride?.driverId!['name'] != null
        ? widget.ride?.driverId!['name'].toString()
        : Get.find<UserController>().user?.name ?? "Driver Not Assigned";

    String? driverImage;
    if (widget.ride?.driverId != null) {
      final img = widget.ride!.driverId!['image'];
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

    final rating =
        widget.ride?.driverId != null &&
            widget.ride?.driverId!['rating'] != null
        ? double.tryParse(
                widget.ride!.driverId!['rating'].toString(),
              )?.toStringAsFixed(1) ??
              "0.0"
        : "0.0";

    String formattedDate = "Unknown Date";
    String formattedTime = "";
    if (widget.ride?.createdAt != null) {
      try {
        final date = DateTime.parse(widget.ride!.createdAt!).toLocal();
        formattedDate = DateFormat("dd/MM/yyyy").format(date);
        formattedTime = DateFormat("hh:mm a").format(date);
      } catch (e) {
        // keep defaults
      }
    }

    final apiTotalFare = widget.ride?.totalFare ?? 0.0;
    final waitingCharge = widget.ride?.waitingCharge ?? 0.0;
    final pendingDue = widget.ride?.pendingDue ?? 0.0;
    final promoCodeDiscount = widget.ride?.promoCodeDiscount ?? 0.0;

    final rideCharge = apiTotalFare - waitingCharge;
    final finalTotalFare = apiTotalFare + pendingDue - promoCodeDiscount;

    final isCompleted = widget.ride?.orderStatus == 'Completed';
    final isRental = widget.ride?.isRental ?? false;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        titleSpacing: w * .03,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                CustomNavigator.pop(context);
              },
              child: Icon(
                Icons.arrow_back,
                size: w * .06,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .02),
            AppFonts.textPoppins(
              context,
              "Details",
              w * .05,
              FontWeight.w600,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: w * .04,
              vertical: w * .02,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. DRIVER CARD
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(w * 0.04),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        spreadRadius: 1,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Avatar
                      Container(
                        height: w * 0.14,
                        width: w * 0.14,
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
                                size: w * 0.08,
                              )
                            : null,
                      ),
                      SizedBox(width: w * 0.04),

                      // Name & Rating
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              driverName!,
                              style: TextStyle(
                                fontSize: w * 0.045,
                                fontWeight: FontWeight.w600,
                                fontFamily: "Poppins",
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: w * 0.04,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  rating!,
                                  style: TextStyle(
                                    fontSize: w * 0.035,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: "Poppins",
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Date & Type
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                "assets/icons/calendar.png",
                                width: w * 0.035,
                                height: w * 0.035,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 4),
                              Text(
                                formattedDate,
                                style: TextStyle(
                                  fontSize: w * 0.032,
                                  fontFamily: "Poppins",
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Image.asset(
                                "assets/icons/round_trip_icon.png",
                                width: w * 0.04,
                                height: w * 0.04,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 4),
                              Text(
                                widget.ride?.displayOrderType ?? "Ride",
                                style: TextStyle(
                                  fontSize: w * 0.032,
                                  fontFamily: "Poppins",
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: w * 0.06),
                Text(
                  "Ride Details",
                  style: TextStyle(
                    fontSize: w * 0.042,
                    fontWeight: FontWeight.w500,
                    fontFamily: "Poppins",
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: w * 0.03),

                // 2. RIDE DETAILS CARD
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: w * 0.04),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        spreadRadius: 1,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Locations
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: w * 0.04),
                        child: Column(
                          children: [
                            // Pickup
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      color: Colors.green,
                                      size: 12,
                                    ),
                                    Container(
                                      height: 25,
                                      width: 1,
                                      color: Colors.grey[300],
                                    ),
                                  ],
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.ride?.startLocation?['address'] ??
                                        "Pickup Location",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: w * 0.035,
                                      fontFamily: "Poppins",
                                      color: Colors.black87,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            // Drop — hidden for rental rides
                            if (!isRental)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.circle,
                                    color: Colors.red,
                                    size: 12,
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      widget.ride?.endLocation?['address'] ??
                                          "Drop Location",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: w * 0.035,
                                        fontFamily: "Poppins",
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),

                      SizedBox(height: w * 0.04),
                      Divider(
                        color: Colors.grey[200],
                        thickness: 1,
                        indent: w * 0.04,
                        endIndent: w * 0.04,
                      ),
                      SizedBox(height: w * 0.02),

                      // Stats Row
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: w * 0.04),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                              context,
                              "assets/icons/moneys.png",
                              "₹${finalTotalFare.toStringAsFixed(0)}",
                              w,
                            ),
                            if (isRental)
                              _buildStatItem(
                                context,
                                "assets/icons/clock.png",
                                "${widget.ride?.bookedDurationHours ?? 0} hrs booked",
                                w,
                              )
                            else
                              _buildStatItem(
                                context,
                                "assets/icons/routing.png",
                                "${widget.ride?.distance?.toStringAsFixed(2) ?? '0'} km",
                                w,
                              ),
                            _buildStatItem(
                              context,
                              "assets/icons/clock.png",
                              formattedTime,
                              w,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (isCompleted) ...[
                  SizedBox(height: w * 0.06),
                  Text(
                    "Invoice",
                    style: TextStyle(
                      fontSize: w * 0.042,
                      fontWeight: FontWeight.w500,
                      fontFamily: "Poppins",
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: w * 0.03),

                  // 3. INVOICE CARD
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 1,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(w * 0.04),
                          child: Column(
                            children: [
                              // Total Row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Total fare",
                                    style: TextStyle(
                                      fontSize: w * 0.04,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: "Poppins",
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    "₹${finalTotalFare.toStringAsFixed(2)}",
                                    style: TextStyle(
                                      fontSize: w * 0.04,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: "Poppins",
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: w * 0.03),
                              if (isRental) ...[
                                _buildInvoiceRow(
                                  "Base Package",
                                  "₹${((widget.ride?.rentalBillingDetails?['basePackageCost'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}",
                                  w,
                                ),
                                if (((widget.ride?.rentalBillingDetails?['extraTimeCost']
                                                as num?)
                                            ?.toDouble() ??
                                        0) >
                                    0) ...[
                                  SizedBox(height: w * 0.02),
                                  _buildInvoiceRow(
                                    "Extra Time (${widget.ride?.rentalBillingDetails?['extraTimeMinutes'] ?? 0} min)",
                                    "₹${((widget.ride?.rentalBillingDetails?['extraTimeCost'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}",
                                    w,
                                  ),
                                ],
                                if (((widget.ride?.rentalBillingDetails?['extraDistanceCost']
                                                as num?)
                                            ?.toDouble() ??
                                        0) >
                                    0) ...[
                                  SizedBox(height: w * 0.02),
                                  _buildInvoiceRow(
                                    "Extra Distance (${((widget.ride?.rentalBillingDetails?['extraDistanceKm'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)} km)",
                                    "₹${((widget.ride?.rentalBillingDetails?['extraDistanceCost'] as num?)?.toDouble() ?? 0).toStringAsFixed(2)}",
                                    w,
                                  ),
                                ],
                              ] else ...[
                                _buildInvoiceRow(
                                  "Ride Charge",
                                  "+₹${rideCharge.toStringAsFixed(2)}",
                                  w,
                                ),
                              ],
                              // Waiting charge — only if > 0
                              if ((widget.ride?.waitingCharge ?? 0) > 0) ...[
                                SizedBox(height: w * 0.02),
                                _buildInvoiceRow(
                                  "Waiting Charge",
                                  "+₹${widget.ride!.waitingCharge!.toStringAsFixed(2)}",
                                  w,
                                ),
                              ],
                              // Promo Code Discount — only if > 0
                              if ((widget.ride?.promoCodeDiscount ?? 0) >
                                  0) ...[
                                SizedBox(height: w * 0.02),
                                _buildInvoiceRow(
                                  "Promo Code Discount",
                                  "-₹${widget.ride!.promoCodeDiscount!.toStringAsFixed(2)}",
                                  w,
                                ),
                              ],
                              // Pending Due — only if > 0
                              if ((widget.ride?.pendingDue ?? 0) > 0) ...[
                                SizedBox(height: w * 0.02),
                                _buildInvoiceRow(
                                  "Pending Due",
                                  "+₹${widget.ride!.pendingDue!.toStringAsFixed(2)}",
                                  w,
                                ),
                              ],
                            ],
                          ),
                        ),
                        // Divider(height: 1, color: Colors.grey[200]),
                        // Send Email Action
                        // InkWell(
                        //   onTap: () {},
                        //   child: Padding(
                        //     padding: EdgeInsets.symmetric(
                        //       horizontal: w * 0.04,
                        //       vertical: w * 0.035,
                        //     ),
                        //     child: Row(
                        //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //       children: [
                        //         Text(
                        //           "Send Email",
                        //           style: TextStyle(
                        //             fontSize: w * 0.035,
                        //             fontWeight: FontWeight.w500,
                        //             fontFamily: "Poppins",
                        //             color: Colors.blue,
                        //           ),
                        //         ),
                        //         Icon(
                        //           Icons.chevron_right,
                        //           color: Colors.blue,
                        //           size: w * 0.05,
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: w * 0.25), // Bottom padding for FAB
              ],
            ),
          ),

          if (isCompleted) ...[
            // Floating Download Button
            Positioned(
              bottom: w * 0.06,
              right: w * 0.06,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.1),
                      blurRadius: 5,
                      spreadRadius: 1,
                    ),
                  ],
                  border: Border.all(color: Colors.blue, width: 1),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      if (widget.ride == null) return;

                      try {
                        // Show basic loading if needed, or just proceed
                        final file = await InvoiceHelper.generateInvoice(
                          widget.ride!,
                        );

                        if (context.mounted) {
                          CustomNavigator.push(
                            context,
                            InvoicePdfViewer(
                              filePath: file.path,
                              title: "Invoice - ${widget.ride?.id ?? 'Ride'}",
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          CustomSnackbar.showErrorSnackbar(
                            message: "Failed to generate invoice: $e",
                          );
                        }
                      }
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "View",
                            style: TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.w500,
                              fontFamily: "Poppins",
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.remove_red_eye_outlined,
                            color: Colors.blue,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String imagePath,
    String text,
    double w,
  ) {
    return Row(
      children: [
        Image.asset(
          imagePath,
          width: w * 0.045,
          height: w * 0.045,
          color: Colors.grey[700],
        ),
        SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: w * 0.035,
            fontWeight: FontWeight.w500,
            fontFamily: "Poppins",
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Widget _buildInvoiceRow(String label, String amount, double w) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: w * 0.035,
            fontWeight: FontWeight.w400,
            fontFamily: "Poppins",
            color: Colors.grey[600],
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: w * 0.035,
            fontWeight: FontWeight.w500,
            fontFamily: "Poppins",
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }
}
