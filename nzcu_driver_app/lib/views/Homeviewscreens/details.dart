import 'package:flutter/material.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';

class Details {
  Widget riderDetails(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: w * 0.02),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(width: w * 0.03),
            SizedBox(
              width: w * 0.35,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomText(
                    text: 'Amaan Shaikh',
                    textColor: ColorsList.titleTextColor,
                    textFontSize: w * 0.04,
                    textFontWeight: FontWeight.w400,
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.star_rate_rounded,
                        color: Colors.amber,
                        size: w * 0.04,
                      ),
                      CustomText(
                        text: '4.5',
                        textColor: ColorsList.subtitleTextColor,
                        textFontSize: w * 0.03,
                        textFontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: w * 0.05),
            SizedBox(
              width: w * 0.28,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.005,
                  vertical: w * 0.005,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        SizedBox(width: w * 0.02),
                        CustomText(
                          text: '12/09/2025',
                          textColor: ColorsList.subtitleTextColor,
                          textFontSize: w * 0.03,
                          textFontWeight: FontWeight.w400,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        SizedBox(width: w * 0.02),
                        CustomText(
                          text: 'Round Trip',
                          textColor: ColorsList.subtitleTextColor,
                          textFontSize: w * 0.035,
                          textFontWeight: FontWeight.w400,
                        ),
                      ],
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

  Widget rideLocations(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomImages.images(
              'assets/icons/greenDot.png',
              w * 0.04,
              w * 0.04,
            ),
            SizedBox(width: w * 0.04),
            Expanded(
              child: CustomText(
                text: 'C95F+J2M, Manikonda Jagir, Hyderabad, Telangana 500089',
                textColor: ColorsList.titleTextColor,
                textFontSize: w * 0.03,
                textFontWeight: FontWeight.w400,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: w * 0.03),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomImages.images('assets/icons/redDot.png', w * 0.04, w * 0.04),
            SizedBox(width: w * 0.04),
            Expanded(
              child: CustomText(
                text: 'C95F+J2M, Manikonda Jagir, Hyderabad, Telangana 500089',
                textColor: ColorsList.titleTextColor,
                textFontSize: w * 0.03,
                textFontWeight: FontWeight.w400,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget rideCostDetails(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CustomImages.images('assets/icons/clockIcon.png', w * 0.045, w * 0.045),
        SizedBox(width: w * 0.02),
        CustomText(
          text: '05:03 Pm',
          textColor: ColorsList.titleTextColor,
          textFontSize: w * 0.035,
          textFontWeight: FontWeight.w400,
        ),
        SizedBox(width: w * 0.02),
        CircleAvatar(radius: 2, backgroundColor: ColorsList.subtitleTextColor),
        CustomText(
          text: ' 12/09/2025',
          textColor: ColorsList.titleTextColor,
          textFontSize: w * 0.035,
          textFontWeight: FontWeight.w400,
        ),
        const Spacer(),
        SizedBox(width: w * 0.02),
        CustomText(
          text: '₹250',
          textColor: AppColors.green,
          textFontSize: w * 0.035,
          textFontWeight: FontWeight.w600,
        ),
      ],
    );
  }

  Widget invoice(BuildContext context, dynamic orderData) {
    final double w = MediaQuery.of(context).size.width;

    final Map<String, dynamic> data = orderData is Map
        ? Map<String, dynamic>.from(orderData)
        : <String, dynamic>{};

    final double totalFare = data['totalFare'] is num
        ? (data['totalFare'] as num).toDouble()
        : 0.0;

    final double pendingDue = data['pendingDue'] is num
        ? (data['pendingDue'] as num).toDouble()
        : 0.0;

    final waitingDetails = data['waitingChargeDetails'];

    final Map<String, dynamic>? waitingData = waitingDetails is Map
        ? Map<String, dynamic>.from(waitingDetails)
        : null;

    final double waitingCharge = waitingData?['totalCharge'] is num
        ? (waitingData!['totalCharge'] as num).toDouble()
        : 0.0;

    final int waitingMinutes = waitingData?['chargeableMinutes'] is num
        ? (waitingData!['chargeableMinutes'] as num).toInt()
        : 0;

    final double grandTotal = totalFare + pendingDue;

    final List<Map<String, dynamic>> breakupLines = [];

    breakupLines.add({
      'name': 'Ride Fare',
      'amount': totalFare,
      'subtitle': null,
    });

    if (waitingCharge > 0) {
      breakupLines.add({
        'name': 'Waiting Charges',
        'amount': waitingCharge,
        'subtitle': '($waitingMinutes min, included in Ride Fare)',
      });
    }

    if (pendingDue > 0) {
      breakupLines.add({
        'name': 'Pending Due',
        'amount': pendingDue,
        'subtitle': null,
      });
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.2),
            spreadRadius: 2,
            blurRadius: 3,
          ),
        ],
        borderRadius: BorderRadius.circular(w * 0.03),
      ),
      child: Column(
        children: [
          SizedBox(height: w * 0.04),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.04),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: 'Fare Breakup',
                  textColor: ColorsList.titleTextColor,
                  textFontSize: w * 0.04,
                  textFontWeight: FontWeight.w600,
                ),
                const SizedBox.shrink(),
              ],
            ),
          ),
          SizedBox(height: w * 0.02),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.04),
            child: Column(
              children: breakupLines.map((line) {
                final String name = line['name'] as String;
                final double amount = line['amount'] as double;
                final String? subtitle = line['subtitle'] as String?;

                return Padding(
                  padding: EdgeInsets.symmetric(vertical: w * 0.008),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: CustomText(
                              text: name,
                              textColor: ColorsList.titleTextColor,
                              textFontSize: w * 0.036,
                              textFontWeight: FontWeight.w400,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.currency_rupee,
                                size: w * 0.034,
                                color: ColorsList.titleTextColor,
                              ),
                              CustomText(
                                text: amount.toStringAsFixed(
                                  amount == amount.roundToDouble() ? 0 : 2,
                                ),
                                textColor: ColorsList.titleTextColor,
                                textFontSize: w * 0.036,
                                textFontWeight: FontWeight.w400,
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: EdgeInsets.only(top: w * 0.005),
                          child: CustomText(
                            text: subtitle,
                            textColor: ColorsList.subtitleTextColor,
                            textFontSize: w * 0.028,
                            textFontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.03),
            child: const Divider(thickness: 1),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: w * 0.04,
              vertical: w * 0.015,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: 'Total Payable',
                  textColor: ColorsList.titleTextColor,
                  textFontSize: w * 0.042,
                  textFontWeight: FontWeight.w600,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.currency_rupee,
                      size: w * 0.042,
                      color: ColorsList.titleTextColor,
                    ),
                    CustomText(
                      text: grandTotal.toStringAsFixed(
                        grandTotal == grandTotal.roundToDouble() ? 0 : 2,
                      ),
                      textColor: ColorsList.titleTextColor,
                      textFontSize: w * 0.042,
                      textFontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: w * 0.02),
        ],
      ),
    );
  }
}
