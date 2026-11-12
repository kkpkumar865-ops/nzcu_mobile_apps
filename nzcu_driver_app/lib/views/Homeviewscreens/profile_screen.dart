import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nzcu_driver/controllers/profile_controllers/driverid_controller.dart';
import 'package:nzcu_driver/services/apiservices/auth_api_service.dart';
import 'package:nzcu_driver/services/apiservices/socket_manager.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/services/storage_helper.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/views/auth/login_screen.dart';
import 'package:nzcu_driver/views/profile_screens/edit_profile.dart';
import 'package:nzcu_driver/views/profile_screens/help_related/help_screen.dart';
import 'package:nzcu_driver/views/profile_screens/notification_screen.dart';
import 'package:nzcu_driver/views/profile_screens/payment_screen.dart';
import 'package:nzcu_driver/views/profile_screens/privacy_policy.dart';
import 'package:nzcu_driver/views/profile_screens/rating.dart';
import 'package:nzcu_driver/views/profile_screens/terms_condition.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final DriveridController driveridController = Get.put(DriveridController());

  final List<IconData> firstIconsList = [
    Icons.payment,
    Icons.star_rate,
    Icons.notifications,
  ];

  final List<Widget> firstScreens = [
    const PaymentScreen(),
    Review(),
    const NotificationScreen(),
  ];

  final List<String> firstTitleList = ['Payment', 'Rating', 'Notifications'];

  final List<IconData> secondIconsList = [
    Icons.help,
    Icons.description,
    Icons.privacy_tip,
  ];

  final List<Widget> secondScreens = [
    const HelpScreen(),
    const TermsCondition(),
    const PrivacyPolicy(),
  ];

  final List<String> secondTitleList = [
    'Help & Support',
    'Terms & Conditions',
    'Privacy Policy',
  ];

  String? driverName;
  String? driverPhone;
  String? profileImage;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadDriverDetails();
  }

  Future<void> _loadDriverDetails() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      driverName = prefs.getString('driver_name');
      driverPhone = prefs.getString('driver_mobile');
      profileImage = prefs.getString('driver_image');
    });
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: Transform.translate(
          offset: Offset(width * -0.15, 0),
          child:
              AppFonts.textRubik(
                    context,
                    'Profile',
                    width * 0.055,
                    FontWeight.w600,
                    AppColors.black,
                    TextAlign.center,
                    TextOverflow.ellipsis,
                    maxLines: 1,
                  )
                  .animate()
                  .fade(duration: 800.ms)
                  .scale(begin: const Offset(0.95, 0.95)),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: width * 0.02),
        children: [
          SizedBox(height: width * 0.02),
          _profileCard(width),
          SizedBox(height: width * 0.02),
          _menuCard(width, firstIconsList, firstTitleList, firstScreens),
          SizedBox(height: width * 0.02),
          _menuCard(width, secondIconsList, secondTitleList, secondScreens),
          SizedBox(height: width * 0.02),
          _logoutButton(width),
          SizedBox(height: width * 0.03),
        ],
      ),
    );
  }

  Widget _profileCard(double width) {
    return Card(
      elevation: 1,
      color: ColorsList.scaffoldColor,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(width * 0.04),
            child: Obx(() {
              final driver = driveridController.driveridresponse.value?.driver;

              final currentImage = driver?.image ?? profileImage ?? '';
              final currentName = driver?.name ?? driverName ?? '';
              final currentPhone = driver?.phone ?? driverPhone ?? '';

              return Row(
                children: [
                  CircleAvatar(
                    radius: width * 0.07,
                    backgroundColor: Colors.grey.shade300,
                    child: ClipOval(
                      child: CustomNetworkImage(
                        imageUrl: currentImage.isNotEmpty
                            ? '${ApiPath.imagebaseUrl}$currentImage'
                                  '?v=${driveridController.imageCacheBuster.value}'
                            : '',
                        width: width * 0.14,
                        height: width * 0.14,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.03),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: currentName,
                          textFontSize: width * 0.05,
                          textFontWeight: FontWeight.w500,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        CustomText(
                          text: '+91 $currentPhone',
                          textFontSize: width * 0.04,
                          textFontWeight: FontWeight.w400,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
          const Divider(),
          GestureDetector(
            onTap: () => CustomNavigator.push(
              context,
              const EditProfile(),
              transition: TransitionType.slideLeft,
            ),
            child: customMenuItemsButton(Icons.edit, 'Edit Profile'),
          ),
          SizedBox(height: width * 0.02),
        ],
      ),
    );
  }

  Widget _menuCard(
    double width,
    List<IconData> icons,
    List<String> titles,
    List<Widget> screens,
  ) {
    assert(icons.length == titles.length && titles.length == screens.length);

    return Column(
      children: List.generate(icons.length, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: width * 0.02),
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => CustomNavigator.push(
                context,
                screens[index],
                transition: TransitionType.slideLeft,
              ),
              child: customMenuItemsButton(icons[index], titles[index]),
            ),
          ),
        );
      }),
    );
  }

  Widget _logoutButton(double width) {
    return GestureDetector(
      onTap: _showLogoutDialog,
      child: Card(
        elevation: 1,
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(width * 0.04),
          child: Row(
            children: [
              Icon(
                Icons.logout,
                size: width * 0.06,
                color: ColorsList.mainButtonColor,
              ),
              SizedBox(width: width * 0.03),
              CustomText(
                text: 'Logout',
                textFontSize: width * 0.04,
                textFontWeight: FontWeight.w500,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget customMenuItemsButton(IconData icon, String title) {
    final double width = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(width * 0.04),
      child: Row(
        children: [
          Icon(icon, size: width * 0.06, color: ColorsList.mainButtonColor),
          SizedBox(width: width * 0.03),
          Expanded(
            child: CustomText(
              text: title,
              textFontSize: width * 0.04,
              textFontWeight: FontWeight.w500,
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: width * 0.04),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    final double width = MediaQuery.of(context).size.width;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.white,
          insetPadding: EdgeInsets.symmetric(horizontal: width * 0.03),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: width * 0.1),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.2,
                  vertical: width * 0.05,
                ),
                child: CustomImages.images(
                  'assets/images/logout_image.png',
                  width * 0.45,
                  width * 0.45,
                ),
              ),
              CustomText(
                text: 'Logout',
                textColor: ColorsList.titleTextColor,
                textFontSize: width * 0.07,
                textFontWeight: FontWeight.w500,
              ),
              CustomText(
                text: 'Are you sure you want to logout?',
                textColor: ColorsList.subtitleTextColor,
                textFontSize: width * 0.045,
                textFontWeight: FontWeight.w400,
              ),
              SizedBox(height: width * 0.05),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                child: AppButtons.solid(
                  context: dialogContext,
                  text: 'Logout',
                  onClicked: () async {
                    if (_isLoggingOut) return;

                    setState(() => _isLoggingOut = true);
                    Navigator.of(dialogContext).pop();
                    await _performLogout();
                  },
                  isFullWidth: true,
                  backgroundColor: ColorsList.mainButtonColor,
                  textColor: ColorsList.mainButtonTextColor,
                  fontSize: width * 0.045,
                  height: width * 0.140,
                  radius: 12,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.04),
                child: AppButtons.solid(
                  context: dialogContext,
                  text: 'Cancel',
                  onClicked: () => Navigator.of(dialogContext).pop(),
                  isFullWidth: true,
                  backgroundColor: AppColors.white,
                  textColor: AppColors.mediumGray,
                  fontSize: width * 0.045,
                  height: width * 0.140,
                  radius: 12,
                ),
              ),
              SizedBox(height: width * 0.05),
            ],
          ),
        );
      },
    );
  }

  Future<void> _performLogout() async {
    try {
      await AuthApiService.logoutBackend();
    } catch (error) {
      debugPrint('Backend logout failed: $error');
    }

    try {
      await SocketManager().logout();
    } catch (error) {
      debugPrint('Socket logout failed: $error');
    }

    try {
      await StorageHelper.instance.clearSession();
    } catch (error) {
      debugPrint('Session cleanup failed: $error');
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (error) {
      debugPrint('Preferences cleanup failed: $error');
    }

    if (!mounted) return;

    CustomNavigator.removeUntil(
      context,
      const LoginScreen(),
      transition: TransitionType.fade,
    );
  }
}
