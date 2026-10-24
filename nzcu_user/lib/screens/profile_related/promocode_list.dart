import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/wallet/promocode_controller.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

class PromocodeListScreen extends StatefulWidget {
  const PromocodeListScreen({super.key});

  @override
  State<PromocodeListScreen> createState() => _PromocodeListScreenState();
}

class _PromocodeListScreenState extends State<PromocodeListScreen> {
  final controller = Get.put(PromocodeController());

  @override
  void initState() {
    super.initState();
    controller.fetchPromocodes();
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        titleSpacing: w * .03,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                CustomNavigator.pop(context);
              },
              child: Icon(
                Icons.arrow_back,
                size: w * .07,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .035),
            AppFonts.textPoppins(
              context,
              "All Promocodes",
              w * .05,
              FontWeight.w500,
              const Color.fromRGBO(36, 39, 49, 1),
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryblue),
          );
        }

        if (controller.promocodes.isEmpty) {
          return Center(
            child: AppFonts.textPoppins(
              context,
              "No Promocodes Available",
              w * .04,
              FontWeight.w500,
              AppColors.mediumGray,
              TextAlign.center,
              TextOverflow.visible,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchPromocodes(),
          color: AppColors.primaryblue,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(
              horizontal: w * 0.04,
              vertical: w * 0.02,
            ),
            itemCount: controller.promocodes.length,
            separatorBuilder: (context, index) => SizedBox(height: w * 0.04),
            itemBuilder: (context, index) {
              final promo = controller.promocodes[index];
              return Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: AppColors.lightGray.withOpacity(0.5),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * 0.04,
                        vertical: w * 0.03,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightYellow.withOpacity(0.3),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.local_offer_outlined,
                            color: AppColors.primaryRed2,
                            size: w * 0.05,
                          ),
                          SizedBox(width: w * 0.02),
                          Expanded(
                            child: AppFonts.textPoppins(
                              context,
                              promo.code ?? "CODE",
                              w * 0.045,
                              FontWeight.w600,
                              AppColors.black,
                              TextAlign.start,
                              TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: w * 0.03,
                              vertical: w * 0.01,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primaryRed2),
                            ),
                            child: AppFonts.textPoppins(
                              context,
                              "APPLY",
                              w * 0.03,
                              FontWeight.w600,
                              AppColors.primaryRed2,
                              TextAlign.center,
                              TextOverflow.visible,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(w * 0.04),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppFonts.textPoppins(
                            context,
                            "Get up to ₹${promo.maxDiscountAmount ?? promo.flatDiscountAmount ?? 0} OFF",
                            w * 0.04,
                            FontWeight.w600,
                            Colors.green[700]!,
                            TextAlign.start,
                            TextOverflow.visible,
                          ),
                          SizedBox(height: w * 0.01),
                          AppFonts.textPoppins(
                            context,
                            promo.description ??
                                "Use this code to get discount",
                            w * 0.032,
                            FontWeight.w400,
                            AppColors.mediumGray,
                            TextAlign.start,
                            TextOverflow.visible,
                          ),
                          if (promo.minAmount != null) ...[
                            SizedBox(height: w * 0.02),
                            Divider(
                              color: AppColors.lightGray.withOpacity(0.5),
                              height: 1,
                            ),
                            SizedBox(height: w * 0.02),
                            AppFonts.textPoppins(
                              context,
                              "Min Order: ₹${promo.minAmount}",
                              w * 0.03,
                              FontWeight.w500,
                              AppColors.darkGray,
                              TextAlign.start,
                              TextOverflow.visible,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fade().slideY(begin: 0.1, end: 0, duration: 300.ms);
            },
          ),
        );
      }),
    );
  }
}
