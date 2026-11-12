import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_driver/modals/home_modals/ride_history_response.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/views/support_screens/create_ticket_screen.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';

class TripDetailsScreen extends StatelessWidget {
  final Datum ride;

  const TripDetailsScreen({super.key, required this.ride});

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

  Color _getStatusColor() {
    switch (ride.orderStatus?.toLowerCase()) {
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    final dateInfo = _formatDateTime(ride.createdAt);
    final formattedDate = '${dateInfo['date']} - ${dateInfo['time']}';

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: AppFonts.textPoppins(
          context,
          "Trip Details",
          w * 0.045,
          FontWeight.w600,
          AppColors.black,
          TextAlign.center,
          TextOverflow.ellipsis,
          maxLines: 1,
        ),
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.black),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: w * 0.05,
            vertical: h * 0.02,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderSection(context, w, formattedDate),
              SizedBox(height: h * 0.03),

              _buildLocationSection(context, w),
              SizedBox(height: h * 0.03),

              AppFonts.textPoppins(
                context,
                "Passenger: ${ride.userId?.name ?? 'Unknown'}",
                w * 0.045,
                FontWeight.w600,
                AppColors.black,
                TextAlign.left,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
              SizedBox(height: h * 0.02),

              _buildRideStatsSection(context, w),
              SizedBox(height: h * 0.02),

              _buildFareDetailsSection(context, w),
              SizedBox(height: h * 0.02),

              if (ride.orderStatus?.toLowerCase() == 'cancelled')
                _buildCancellationSection(context, w),

              SizedBox(height: h * 0.02),

              AppButtons.solid(
                context: context,
                text: "Need Help?",
                onClicked: () {
                  CustomNavigator.push(
                    context,
                    CreateTicketScreen(
                      prefilledCategory: 'rideIssue',
                      relatedOrderId: ride.id,
                    ),
                  );
                },
                backgroundColor: AppColors.primaryRed.withValues(alpha: 0.1),
                textColor: AppColors.primaryRed,
                isFullWidth: true,
                radius: 12.0,
                height: w * 0.14,
                fontSize: w * 0.045,
              ),
              SizedBox(height: h * 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(
    BuildContext context,
    double w,
    String formattedDate,
  ) {
    final statusColor = _getStatusColor();

    return Container(
      padding: EdgeInsets.all(w * 0.04),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(w * 0.03),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFonts.textPoppins(
                context,
                "Status",
                w * 0.03,
                FontWeight.w400,
                AppColors.black.withValues(alpha: 0.6),
                TextAlign.left,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
              AppFonts.textPoppins(
                context,
                ride.orderStatus ?? "Unknown",
                w * 0.04,
                FontWeight.w600,
                statusColor,
                TextAlign.left,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppFonts.textPoppins(
                context,
                "Date & Time",
                w * 0.03,
                FontWeight.w400,
                AppColors.black.withValues(alpha: 0.6),
                TextAlign.right,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
              AppFonts.textPoppins(
                context,
                formattedDate,
                w * 0.035,
                FontWeight.w600,
                AppColors.black,
                TextAlign.right,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection(BuildContext context, double w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppFonts.textPoppins(
          context,
          "Trip Route",
          w * 0.04,
          FontWeight.w600,
          AppColors.black,
          TextAlign.left,
          TextOverflow.clip,
          maxLines: 1,
        ),
        SizedBox(height: w * 0.04),
        Row(
          children: [
            Column(
              children: [
                Icon(Icons.circle, color: Colors.green, size: w * 0.04),
                Container(
                  width: 2,
                  height: w * 0.1,
                  color: Colors.grey.withValues(alpha: 0.4),
                ),
                Icon(Icons.location_on, color: Colors.red, size: w * 0.05),
              ],
            ),
            SizedBox(width: w * 0.04),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppFonts.textPoppins(
                    context,
                    ride.startLocation?.address ?? "Unknown Pickup Location",
                    w * 0.035,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  SizedBox(height: w * 0.05),
                  AppFonts.textPoppins(
                    context,
                    ride.endLocation?.address ?? "Unknown Dropoff Location",
                    w * 0.035,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRideStatsSection(BuildContext context, double w) {
    return Container(
      padding: EdgeInsets.all(w * 0.04),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(w * 0.03),
        border: Border.all(color: AppColors.lightGray.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatColumn(
            context,
            w,
            Icons.directions_car,
            ride.vehicleSubType?.name ??
                ride.vehicleId?.vehicleName ??
                ride.vehicleType?.name ??
                "Vehicle",
            "Type",
          ),
          _buildStatColumn(
            context,
            w,
            Icons.route,
            "${ride.distance?.toStringAsFixed(1) ?? "0"} km",
            "Distance",
          ),
          _buildStatColumn(
            context,
            w,
            Icons.access_time,
            "${ride.duration ?? 0} mins",
            "Duration",
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(
    BuildContext context,
    double w,
    IconData icon,
    String value,
    String label,
  ) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryRed, size: w * 0.06),
          SizedBox(height: w * 0.02),
          AppFonts.textPoppins(
            context,
            value,
            w * 0.035,
            FontWeight.w600,
            AppColors.black,
            TextAlign.center,
            TextOverflow.ellipsis,
            maxLines: 1,
          ),
          AppFonts.textPoppins(
            context,
            label,
            w * 0.03,
            FontWeight.w400,
            AppColors.black.withValues(alpha: 0.6),
            TextAlign.center,
            TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildFareDetailsSection(BuildContext context, double w) {
    return Container(
      padding: EdgeInsets.all(w * 0.05),
      decoration: BoxDecoration(
        color: AppColors.lightGray.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(w * 0.03),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppFonts.textPoppins(
            context,
            "Fare Details",
            w * 0.04,
            FontWeight.w600,
            AppColors.black,
            TextAlign.left,
            TextOverflow.ellipsis,
            maxLines: 1,
          ),
          SizedBox(height: w * 0.04),
          _buildFareRow(
            context,
            w,
            "Payment Method",
            ride.paymentMethod?.toUpperCase() ?? "UNKNOWN",
          ),
          SizedBox(height: w * 0.02),
          _buildFareRow(context, w, "Order Type", ride.orderType ?? "Normal"),
          SizedBox(height: w * 0.04),
          const Divider(),
          SizedBox(height: w * 0.04),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppFonts.textPoppins(
                context,
                "Total Fare",
                w * 0.04,
                FontWeight.w600,
                AppColors.black,
                TextAlign.left,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
              AppFonts.textPoppins(
                context,
                "₹${ride.totalFare ?? 0}",
                w * 0.05,
                FontWeight.w700,
                AppColors.primaryRed,
                TextAlign.right,
                TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFareRow(
    BuildContext context,
    double w,
    String label,
    String value,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppFonts.textPoppins(
          context,
          label,
          w * 0.035,
          FontWeight.w400,
          AppColors.black.withValues(alpha: 0.7),
          TextAlign.left,
          TextOverflow.ellipsis,
          maxLines: 1,
        ),
        AppFonts.textPoppins(
          context,
          value,
          w * 0.035,
          FontWeight.w600,
          AppColors.black,
          TextAlign.right,
          TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }

  Widget _buildCancellationSection(BuildContext context, double w) {
    final cancellationHistory = ride.cancellationHistory;

    if (cancellationHistory == null || cancellationHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    final cancelData = cancellationHistory.last;

    return Container(
      padding: EdgeInsets.all(w * 0.04),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.05),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(w * 0.03),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppFonts.textPoppins(
            context,
            "Cancellation Details",
            w * 0.035,
            FontWeight.w600,
            Colors.red,
            TextAlign.left,
            TextOverflow.ellipsis,
            maxLines: 1,
          ),
          SizedBox(height: w * 0.02),
          AppFonts.textPoppins(
            context,
            "Cancelled By: ${cancelData.cancelledBy ?? 'Unknown'}",
            w * 0.035,
            FontWeight.w500,
            AppColors.black,
            TextAlign.left,
            TextOverflow.ellipsis,
            maxLines: 1,
          ),
          if (ride.cancellationReason != null &&
              ride.cancellationReason!.isNotEmpty) ...[
            SizedBox(height: w * 0.01),
            AppFonts.textPoppins(
              context,
              "Reason: ${ride.cancellationReason}",
              w * 0.035,
              FontWeight.w400,
              AppColors.black.withValues(alpha: 0.7),
              TextAlign.left,
              TextOverflow.clip,
              maxLines: 3,
            ),
          ],
        ],
      ),
    );
  }
}
