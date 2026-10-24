import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/faq_controller.dart';
import 'package:nzcu_user/screens/home_related/rental_screens/chat_screen.dart';
import 'package:nzcu_user/screens/profile_related/help_related_screens/ride_and_billing_screen.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/app_buttons.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  late final FaqController _faqController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _faqController = Get.put(FaqController());
    _faqController.fetchCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _faqController.searchQuery.value = ''; // Reset search when leaving
    super.dispose();
  }

  Future<void> launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'support@nzcu.com',
      query: encodeQueryParameters({'subject': 'Support Request - NZCU User'}),
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched) {
      CustomSnackbar.showErrorSnackbar(message: 'Could not open email app');
    }
  }

  String encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double w = MediaQuery.of(context).size.width;
    final width = size.width;
    final height = size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        titleSpacing: w * .03,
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
              "Help & Support",
              w * .05,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: ListView.builder(
        itemCount: 1,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.symmetric(horizontal: w * .025),
          // child: Card(
          //   elevation: 1,
          //   color: AppColors.white,
          //   child: Column(
          //     mainAxisSize: MainAxisSize.min,
          //     children: List.generate(6, (index) {
          //       return Column(
          //         children: [
          //           index == 0 ? SizedBox(height: w * .02) : SizedBox.shrink(),
          //           GestureDetector(
          //             onTap: () {
          //               index == 1
          //                   ?
          //                     // CustomNavigator.push(context, RideBillingScreen())
          //                     CustomNavigator.push(context, DemoScreen())
          //                   : null;
          //             },
          //             child: customMenuItemsButton(
          //               imagesPathList[index],
          //               titleList[index],

          //               //? navigate screen=======================
          //             ),
          //           ),
          //           index < 5
          //               ? Divider(indent: w * .13, color: AppColors.black)
          //               : SizedBox.shrink(),
          //           index == 5 ? SizedBox(height: w * .02) : SizedBox.shrink(),
          //         ],
          //       );
          //     }),
          //   ),
          // ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: height * 0.062,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    _faqController.searchQuery.value = value;
                  },
                  decoration: InputDecoration(
                    hintText: 'Search Topics...',
                    hintStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: width * 0.04,
                    ),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                    suffixIcon: Obx(
                      () => _faqController.searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: Icon(Icons.clear, color: Colors.grey[600]),
                              onPressed: () {
                                _searchController.clear();
                                _faqController.searchQuery.value = '';
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: height * 0.015,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: w * .03),
                child: AppFonts.textPoppins(
                  context,
                  "Common Topics",
                  w * .04,
                  FontWeight.w500,
                  AppColors.black,
                  TextAlign.start,
                  TextOverflow.visible,
                ),
              ),

              /// Dynamic FAQ categories from API
              Obx(() {
                if (_faqController.isLoadingCategories.value) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (_faqController.filteredCategories.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: w * .04),
                    child: Center(
                      child: AppFonts.textPoppins(
                        context,
                        _faqController.searchQuery.value.isEmpty
                            ? "No topics available"
                            : "No matching topics found",
                        w * .035,
                        FontWeight.w400,
                        AppColors.mediumGray,
                        TextAlign.center,
                        TextOverflow.visible,
                      ),
                    ),
                  );
                }

                return Container(
                  constraints: BoxConstraints(maxHeight: height * 0.38),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.white,
                          Colors.white.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.7, 0.9, 1.0],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.dstIn,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          _faqController.filteredCategories.length,
                          (i) {
                            final category =
                                _faqController.filteredCategories[i];
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: w * .02),
                              child: GestureDetector(
                                onTap: () {
                                  CustomNavigator.push(
                                    context,
                                    RideAndBillingScreen(
                                      categoryId: category.id,
                                      categoryName: category.name,
                                    ),
                                    transition: TransitionType.slideLeft,
                                  );
                                },
                                child: _helpItemCard(
                                  context: context,
                                  w: w,
                                  title: category.name,
                                  subtitle: category.description,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              }),

              Padding(
                padding: EdgeInsets.symmetric(vertical: w * .03),
                child: AppFonts.textPoppins(
                  context,
                  "Still need help?",
                  w * .04,
                  FontWeight.w500,
                  AppColors.black,
                  TextAlign.start,
                  TextOverflow.visible,
                ),
              ),
              Container(
                width: w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.white,
                  border: Border.all(color: AppColors.lightGray),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * .02,
                    vertical: w * .02,
                  ),
                  child: Column(
                    // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomImages.images(
                        "assets/images/help1.png",
                        w * .6,
                        w * .4,
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        // crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: w * .05),
                            child: AppFonts.textPoppins(
                              context,
                              "If you can't find the answer you're looking for, our support team is ready to assist you.",
                              w * .028,
                              FontWeight.w500,
                              AppColors.black,
                              TextAlign.center,
                              TextOverflow.visible,
                              maxLines: 2,
                            ),
                          ),
                          SizedBox(height: w * .03),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(left: w * .02),
                                child: AppButtons.solid(
                                  context: context,
                                  text: "Chat with us",
                                  onClicked: () {
                                    CustomNavigator.push(
                                      context,
                                      ChatScreen(
                                        orderId:
                                            "support_${DateTime.now().millisecondsSinceEpoch}",
                                        driverId: "admin",
                                        driverName: "NZCU Support",
                                      ),
                                      transition: TransitionType.slideLeft,
                                    );
                                  },

                                  width: w * .42,
                                  height: w * .1,
                                  fontSize: w * .035,
                                  fontWeight: FontWeight.w500,
                                  textColor: AppColors.black,
                                  // backgroundColor: AppColors.lightGray,
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(right: w * .02),
                                child: AppButtons.solid(
                                  context: context,
                                  text: "Email Support",
                                  onClicked: () {
                                    launchEmail();
                                  },

                                  width: w * .42,
                                  height: w * .1,
                                  fontSize: w * .035,
                                  fontWeight: FontWeight.w500,
                                  textColor: AppColors.mediumGray,
                                  backgroundColor: AppColors.lightGray,
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                            ],
                          ),
                          // AppFormFields.custTextFormOther(
                          //   context: context,
                          //   hintText: "hintText",
                          //   controller: coupanCodeController,
                          //   width: w * .5,
                          // ),

                          // Buttons(
                          //   buttonColor: ColorsList.coupanButtonBackgroundColor,
                          //   buttonWidth: w * .27,
                          //   buttonHeight: w * .1,
                          //   onTap: () {},
                          //   buttonText: CustomText(
                          //     text: "CFMYAGO",
                          //     textColor: ColorsList.titleTextColor,
                          //     textFontSize: w * .035,
                          //     textFontWeight: FontWeight.w500,
                          //     textalign: TextAlign.end,
                          //   ),
                          //   imageAfterText: CustomImages.images(
                          //     "assets/icons/coupanIcon.png",
                          //     w * .04,
                          //     w * .04,
                          //   ),
                          // ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _helpItemCard({
    required BuildContext context,
    required double w,
    required String title,
    required String subtitle,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lightGray),
        borderRadius: BorderRadius.circular(10),
        color: AppColors.white,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: w * .03, vertical: w * .03),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: w * .02),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: w * .8,
                  child: AppFonts.textPoppins(
                    context,
                    title,
                    w * .04,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.start,
                    TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(
                  width: w * .8,
                  child: AppFonts.textPoppins(
                    context,
                    subtitle,
                    w * .03,
                    FontWeight.w500,
                    AppColors.mediumGray,
                    TextAlign.start,

                    TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
            Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.mediumGray,
              size: w * 0.03,
            ),
          ],
        ),
      ),
    );
  }
}
