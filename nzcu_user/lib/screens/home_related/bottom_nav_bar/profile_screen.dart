import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nzcu_user/screens/popup_screens/popup_screen.dart';
import 'package:nzcu_user/screens/profile_related/edit_profile_screen.dart';
import 'package:nzcu_user/screens/profile_related/help_related_screens/help_screen.dart';
import 'package:nzcu_user/screens/profile_related/notification_screen.dart';
import 'package:nzcu_user/controller/user_controller.dart';
import 'package:nzcu_user/screens/profile_related/wallet_payment_screen.dart';
import 'package:nzcu_user/screens/profile_related/privacy_policy.dart';
import 'package:nzcu_user/screens/profile_related/refer_earn_screen.dart';
import 'package:nzcu_user/screens/profile_related/safety_screen.dart';
import 'package:nzcu_user/screens/profile_related/terms_condition.dart';
import 'package:nzcu_user/utils/custom_images.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';
import 'package:nzcu_user/utils/storage_helper.dart';
import 'package:nzcu_user/controller/permission_controller.dart';
import 'package:nzcu_user/controller/company_controller.dart';

import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final storage = Get.find<StorageHelper>();
  late Map<String, dynamic> userData;
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );
  // Auth authController = Get.find<Auth>();
  String imagePath = "assets/images/nzcuCar.png";
  List<IconData> firstIconList = [
    Icons.account_balance_wallet_outlined,
    Icons.health_and_safety_outlined,
    Icons.redeem_outlined,
    Icons.notifications_active_outlined,
  ];
  List firstScreens = [
    WalletPaymentScreen(),
    SafetyScreen(),
    ReferEarnScreen(),
    NotificationScreen(),
  ];
  //? help-screens
  List secondScreens = [HelpScreen(), TermsCondition(), PrivacyPolicy()];
  List<IconData> secondIconList = [
    Icons.help_outline,
    Icons.assignment_outlined,
    Icons.privacy_tip_outlined,
  ];
  List firstTitleList = ["Payment", "Safety", "Refer & Earn", "Notifications"];
  List secondTitleList = ["Help", "Terms & Conditions", "Privacy Policy"];

  @override
  void initState() {
    super.initState();
    userData = storage.getUserDetails();

    // Refresh/Fetch Company Data when entering Profile Section
    if (Get.isRegistered<CompanyController>()) {
      Get.find<CompanyController>().fetchCompanyData();
    } else {
      Get.put(CompanyController());
    }
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        automaticallyImplyLeading: false,
        title: SizedBox(
          child: AppFonts.textPoppins(
            context,
            "Profile",
            w * .055,
            FontWeight.w600,
            AppColors.black,
            TextAlign.start,
            TextOverflow.ellipsis,
          ),
        ),
      ),
      body: SmartRefresher(
        controller: _refreshController,
        enablePullDown: true,
        onRefresh: () async {
          // Refresh user data
          if (Get.isRegistered<UserController>()) {
            await Get.find<UserController>().fetchUserById();
          }
          // Refresh company data
          if (Get.isRegistered<CompanyController>()) {
            await Get.find<CompanyController>().fetchCompanyData();
          }
          _refreshController.refreshCompleted();
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: w * .02),
            child: Column(
              children: [
                // SizedBox(height: w * .03),
                // Obx(
                //   () =>
                Card(
                  elevation: 1,
                  color: AppColors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(() {
                        final userController = Get.find<UserController>();
                        final user = userController.user;

                        final String userName = user?.name?.isNotEmpty == true
                            ? user!.name!
                            : "User";
                        final String userPhone = user?.phone != null
                            ? "+91 ${user!.phone}"
                            : "No Phone Number";
                        final String? userImage = user?.image;

                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: w * .04,
                            vertical: w * .02,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: w * .07,
                                backgroundColor: Colors.grey.shade300,
                                child:
                                    (userImage != null && userImage.isNotEmpty)
                                    ? ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl:
                                              CustomImages.getFullImageUrl(
                                                userImage,
                                              ),
                                          fit: BoxFit.cover,
                                          width: w * .14,
                                          height: w * .14,
                                          errorWidget: (context, url, error) {
                                            return Icon(
                                              Icons.person,
                                              size: w * .1,
                                              color: Colors.white,
                                            );
                                          },
                                        ),
                                      )
                                    : Icon(
                                        Icons.person,
                                        size: w * .1,
                                        color: Colors.white,
                                      ),
                              ),
                              SizedBox(width: w * .02),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppFonts.textPoppins(
                                      context,
                                      userName,
                                      w * .065,
                                      FontWeight.w500,
                                      AppColors.black,
                                      TextAlign.start,
                                      TextOverflow.ellipsis,
                                    ),
                                    AppFonts.textPoppins(
                                      context,
                                      userPhone,
                                      w * .04,
                                      FontWeight.w400,
                                      AppColors.mediumGray,
                                      TextAlign.start,
                                      TextOverflow.ellipsis,
                                    ),
                                    SizedBox(height: w * .01),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      Divider(color: AppColors.lightGray),
                      GestureDetector(
                        onTap: () {
                          CustomNavigator.push(
                            context,
                            EditProfileScreen(),
                            transition: TransitionType.slideLeft,
                          );
                        },
                        child: customMenuItemsButton(
                          Icons.edit_outlined,
                          "Edit",
                        ),
                      ),
                      SizedBox(height: w * .02),
                    ],
                  ),
                ),
                //?Permissions button - separate card
                SizedBox(height: w * .02),
                Padding(
                  padding: EdgeInsets.only(bottom: w * .02),
                  child: Card(
                    elevation: 1,
                    color: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: GestureDetector(
                      onTap: () {
                        // Initialize controller if not exists, then show sheet
                        if (!Get.isRegistered<PermissionController>()) {
                          Get.put(PermissionController());
                        }
                        Get.find<PermissionController>().showPermissionsSheet(
                          context,
                        );
                      },
                      child: customMenuItemsButton(
                        Icons.security_outlined,
                        "Permissions",
                      ),
                    ),
                  ),
                ),
                //?first list of profile menu buttons
                Column(
                  children: List.generate(4, (index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: w * .02),
                      child: Card(
                        elevation: 1,
                        color: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: GestureDetector(
                          onTap: () {
                            CustomNavigator.push(
                              context,
                              firstScreens[index],
                              transition: TransitionType.slideLeft,
                            );
                          },
                          child: customMenuItemsButton(
                            firstIconList[index],
                            firstTitleList[index],
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                //?second list of profile menu buttons - individual cards
                Column(
                  children: List.generate(3, (index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: w * .02),
                      child: Card(
                        elevation: 1,
                        color: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: GestureDetector(
                          onTap: () {
                            CustomNavigator.push(
                              context,
                              secondScreens[index],
                              transition: TransitionType.slideLeft,
                            );
                          },
                          child: customMenuItemsButton(
                            secondIconList[index],
                            secondTitleList[index],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: w * .02),
                GestureDetector(
                  onTap: () {
                    PopupScreen().logout(context);
                  },
                  child: Padding(
                    padding: EdgeInsets.only(bottom: w * .02),
                    child: Card(
                      elevation: 1,
                      color: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: w * .04,
                          vertical: w * .04,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.logout_outlined,
                              color: AppColors.primaryblue,
                              size: w * .06,
                            ),
                            SizedBox(width: w * 0.02),

                            //Title
                            AppFonts.textPoppins(
                              context,
                              "Logout",
                              w * .04,
                              FontWeight.w500,
                              AppColors.black,
                              TextAlign.start,
                              TextOverflow.ellipsis,
                            ),
                            Spacer(),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: AppColors.mediumGray,
                              size: w * 0.04,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: w * .03),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget customMenuItemsButton(
    IconData icon,
    String title,
    //  Widget navigateScreen,
  ) {
    final double w = MediaQuery.of(context).size.width;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(w * .04),
        child: Row(
          children: [
            Icon(icon, size: w * .06, color: AppColors.primaryblue),
            SizedBox(width: w * .03),
            Expanded(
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
            Icon(
              Icons.arrow_forward_ios,
              size: w * .04,
              color: AppColors.mediumGray,
            ),
          ],
        ),
      ),
    );
  }
}
