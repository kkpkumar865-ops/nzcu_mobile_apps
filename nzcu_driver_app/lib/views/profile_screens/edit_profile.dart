import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nzcu_driver/services/baseurl/api_path.dart';
import 'package:nzcu_driver/controllers/profile_controllers/driverid_controller.dart';
import 'package:nzcu_driver/controllers/profile_controllers/edit_profile_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/image_source_picker.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_driver/services/notification_logger_service.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController mobileNumberController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController genderController = TextEditingController();

  final EditProfileController editProfileController = Get.put(
    EditProfileController(),
  );

  final DriveridController driveridController = Get.put(DriveridController());

  File? _profileImage;
  bool _isLoading = true;

  Future<void> _pickProfileImage() async {
    final File? picked = await ImageSourcePicker.pickImage(context);
    if (!mounted || picked == null) return;

    setState(() {
      _profileImage = picked;
    });
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (editProfileController.isLoading.value) return;

    Get.dialog<void>(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      await editProfileController.editProfileMethod(
        image: _profileImage,
        name: fullNameController.text.trim(),
        email: emailController.text.trim(),
        dateOfBirth: dobController.text.trim().isNotEmpty
            ? dobController.text.trim()
            : null,
        gender: genderController.text.trim().isNotEmpty
            ? genderController.text.trim()
            : null,
      );

      await driveridController.driverIdMethod();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to update profile: $error'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (Get.isDialogOpen == true) {
        Get.back<void>();
      }
    }
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter the full name';
    }
    return null;
  }

  Future<void> _loadProfileData() async {
    try {
      await driveridController.driverIdMethod();

      if (!mounted) return;

      final driver = driveridController.driveridresponse.value?.driver;
      if (driver != null) {
        fullNameController.text = driver.name?.toString() ?? '';
        mobileNumberController.text = driver.phone?.toString() ?? '';
        emailController.text = driver.email?.toString() ?? '';
        genderController.text = driver.gender?.toString() ?? '';

        final dateOfBirth = driver.dateOfBirth?.toString();
        if (dateOfBirth != null && dateOfBirth.isNotEmpty) {
          final parsedDate = DateTime.tryParse(dateOfBirth);
          dobController.text = parsedDate != null
              ? DateFormat('dd/MM/yyyy').format(parsedDate)
              : dateOfBirth;
        }
      }
    } catch (error) {
      AppLogger.d('Error loading profile data: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _recoverLostImage();
  }

  Future<void> _recoverLostImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recoveredPath = prefs.getString('recovered_image_path');
      if (recoveredPath != null) {
        await prefs.remove('recovered_image_path');
        final file = File(recoveredPath);

        if (!mounted || !await file.exists()) return;

        setState(() {
          _profileImage = file;
        });
        AppLogger.d('Recovered profile image: $recoveredPath');
      }
    } catch (e) {
      AppLogger.d('_recoverLostImage failed: $e');
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    mobileNumberController.dispose();
    emailController.dispose();
    dobController.dispose();
    genderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double w = MediaQuery.of(context).size.width;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: ColorsList.scaffoldColor,
          automaticallyImplyLeading: false,
          scrolledUnderElevation: 0,
          titleSpacing: w * .03,
          title: Row(
            children: [
              GestureDetector(
                onTap: () => CustomNavigator.pop(context),
                child: Icon(
                  Icons.arrow_back,
                  size: w * .07,
                  color: ColorsList.iconColor,
                ),
              ),
              SizedBox(width: w * .02),
              CustomText(
                text: "Edit Profile",
                textColor: ColorsList.titleTextColor,
                textFontSize: w * .05,
                textFontWeight: FontWeight.w500,
              ),
            ],
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: ColorsList.scaffoldColor,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0,
        titleSpacing: w * .03,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => CustomNavigator.pop(context),
              child: Icon(
                Icons.arrow_back,
                size: w * .07,
                color: ColorsList.iconColor,
              ),
            ),
            SizedBox(width: w * .02),
            CustomText(
              text: "Edit Profile",
              textColor: ColorsList.titleTextColor,
              textFontSize: w * .05,
              textFontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          children: [
            SizedBox(height: w * .03),
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: w * 0.15,
                    backgroundColor: Colors.grey.shade300,
                    child: ClipOval(
                      child: _profileImage != null
                          ? Image.file(
                              _profileImage!,
                              width: w * 0.3,
                              height: w * 0.3,
                              fit: BoxFit.cover,
                            )
                          : CustomNetworkImage(
                              imageUrl:
                                  driveridController
                                          .driveridresponse
                                          .value
                                          ?.driver
                                          ?.image !=
                                      null
                                  ? "${ApiPath.imagebaseUrl}${driveridController.driveridresponse.value!.driver!.image!}?v=${driveridController.imageCacheBuster.value}"
                                  : "",
                              width: w * 0.3,
                              height: w * 0.3,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),

                  Positioned(
                    bottom: 0,
                    right: w * .05,
                    child: GestureDetector(
                      onTap: _pickProfileImage,
                      child: Container(
                        padding: EdgeInsets.all(w * 0.02),
                        decoration: BoxDecoration(
                          color: AppColors.primaryRed,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.edit,
                          size: w * 0.04,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (_profileImage != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _profileImage = null;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryRed,
                            shape: BoxShape.circle,
                          ),
                          padding: EdgeInsets.all(w * 0.01),
                          child: Icon(
                            Icons.close,
                            size: w * 0.04,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(height: w * .01),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: w * .04,
                vertical: w * .02,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppFonts.textPoppins(
                    context,
                    "Full Name",
                    w * 0.04,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.ellipsis,
                  ),
                  SizedBox(height: w * .01),

                  TextFormField(
                    controller: fullNameController,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    validator: _validateName,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[a-zA-Z ]')),
                    ],
                    decoration: InputDecoration(
                      hintText: "e.g. Mahavir",
                      prefixIcon: Icon(
                        Icons.person_outline,
                        size: w * 0.05,
                        color: AppColors.mediumGray,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.primaryRed,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.red, width: 1),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: w * 0.04,
                        vertical: w * 0.03,
                      ),
                    ),
                  ),

                  SizedBox(height: w * .04),

                  AppFonts.textPoppins(
                    context,
                    "Mobile number",
                    w * 0.04,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.ellipsis,
                  ),
                  SizedBox(height: w * .01),

                  TextFormField(
                    controller: mobileNumberController,
                    keyboardType: TextInputType.number,
                    enabled: false,
                    readOnly: true,
                    decoration: InputDecoration(
                      hintText: "Enter mobile number",
                      prefixIcon: Icon(
                        Icons.phone_outlined,
                        size: w * 0.05,
                        color: AppColors.mediumGray,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade200,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.primaryRed,
                          width: 2,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: w * 0.04,
                        vertical: w * 0.03,
                      ),
                    ),
                  ),
                  SizedBox(height: w * .04),

                  AppFonts.textPoppins(
                    context,
                    "Email",
                    w * 0.04,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.ellipsis,
                  ),
                  SizedBox(height: w * .01),

                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: _validateEmail,
                    onFieldSubmitted: (value) {
                      FocusScope.of(context).nextFocus();
                    },
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[a-zA-Z0-9@._-]'),
                      ),
                    ],
                    decoration: InputDecoration(
                      hintText: "e.g. Mahavir@gmail.com",
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        size: w * 0.05,
                        color: AppColors.mediumGray,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.primaryRed,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.red, width: 1),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: w * 0.04,
                        vertical: w * 0.03,
                      ),
                    ),
                  ),

                  SizedBox(height: w * .04),

                  AppFonts.textPoppins(
                    context,
                    "Date of birth",
                    w * 0.04,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.ellipsis,
                  ),
                  SizedBox(height: w * .01),

                  TextFormField(
                    controller: dobController,
                    readOnly: true,
                    onTap: () async {
                      final now = DateTime.now();
                      final defaultDate = DateTime(
                        now.year - 25,
                        now.month,
                        now.day,
                      );
                      DateTime initialDate = defaultDate;

                      final parts = dobController.text.split('/');
                      if (parts.length == 3) {
                        final day = int.tryParse(parts[0]);
                        final month = int.tryParse(parts[1]);
                        final year = int.tryParse(parts[2]);

                        if (day != null && month != null && year != null) {
                          final candidate = DateTime(year, month, day);
                          if (candidate.year == year &&
                              candidate.month == month &&
                              candidate.day == day &&
                              !candidate.isAfter(now)) {
                            initialDate = candidate;
                          }
                        }
                      }

                      final picked = await showDatePicker(
                        context: context,
                        initialDate: initialDate,
                        firstDate: DateTime(1900),
                        lastDate: now,
                      );

                      if (!mounted || picked == null) return;

                      setState(() {
                        dobController.text = DateFormat(
                          'dd/MM/yyyy',
                        ).format(picked);
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "DD/MM/YYYY",
                      prefixIcon: Icon(
                        Icons.cake_outlined,
                        size: w * 0.05,
                        color: AppColors.mediumGray,
                      ),
                      suffixIcon: Icon(
                        Icons.calendar_month,
                        color: AppColors.mediumGray,
                        size: w * 0.055,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.primaryRed,
                          width: 2,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: w * 0.04,
                        vertical: w * 0.03,
                      ),
                    ),
                  ),
                  SizedBox(height: w * .04),

                  AppFonts.textPoppins(
                    context,
                    "Gender",
                    w * 0.04,
                    FontWeight.w500,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.ellipsis,
                  ),
                  SizedBox(height: w * .01),

                  TextFormField(
                    controller: genderController,
                    readOnly: true,
                    onTap: () async {
                      final selected = await showModalBottomSheet<String>(
                        context: context,
                        backgroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                        ),
                        builder: (context) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: w * .04,
                                ),
                                child: Text(
                                  "Select Gender",
                                  style: TextStyle(
                                    fontSize: w * .045,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Divider(height: 1, color: Colors.grey.shade300),
                              ...[
                                "Male",
                                "Female",
                                "Other",
                                "Prefer not to say",
                              ].map((gender) {
                                return ListTile(
                                  title: Text(gender),
                                  onTap: () => Navigator.pop(context, gender),
                                );
                              }).toList(),
                              SizedBox(height: w * .05),
                            ],
                          );
                        },
                      );
                      if (!mounted || selected == null) return;

                      setState(() {
                        genderController.text = selected;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Select Gender",
                      prefixIcon: Icon(
                        Icons.person_outline,
                        size: w * 0.05,
                        color: AppColors.mediumGray,
                      ),
                      suffixIcon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.mediumGray,
                        size: w * 0.065,
                      ),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.mediumGray),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: AppColors.primaryRed,
                          width: 2,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: w * 0.04,
                        vertical: w * 0.03,
                      ),
                    ),
                  ),
                  SizedBox(height: w * .1),

                  Obx(() {
                    final isLoading = editProfileController.isLoading.value;
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _updateProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isLoading
                              ? Colors.grey
                              : AppColors.primaryRed,
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor: Colors.grey,
                          padding: EdgeInsets.symmetric(vertical: w * .04),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          isLoading ? "Updating..." : "Profile Update",
                          style: TextStyle(
                            fontSize: w * .045,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    );
                  }),
                  if (kDebugMode) ...[
                    SizedBox(height: w * .05),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => NotificationLoggerService.exportLogs(),
                        icon: Icon(
                          Icons.bug_report,
                          color: AppColors.mediumGray,
                        ),
                        label: Text(
                          "Export Notification Logs",
                          style: TextStyle(
                            color: AppColors.mediumGray,
                            fontSize: w * .04,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.mediumGray),
                          padding: EdgeInsets.symmetric(vertical: w * .035),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: w * .04),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await NotificationLoggerService.clearLogs();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Notification logs cleared'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                        icon: Icon(
                          Icons.delete_outline,
                          color: AppColors.primaryRed,
                        ),
                        label: Text(
                          "Clear Notification Logs",
                          style: TextStyle(
                            color: AppColors.primaryRed,
                            fontSize: w * .04,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.primaryRed),
                          padding: EdgeInsets.symmetric(vertical: w * .035),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: w * .1),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
