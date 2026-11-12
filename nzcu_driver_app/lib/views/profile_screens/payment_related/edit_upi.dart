import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/profile_controllers/update_bank_and_upi_controller.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/form_field.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class EditUpi extends StatefulWidget {
  final dynamic account;
  final dynamic accountId;

  const EditUpi({super.key, required this.account, required this.accountId});

  @override
  State<EditUpi> createState() => _EditUpiState();
}

class _EditUpiState extends State<EditUpi> {
  late final UpdateBankAndUpiController updateBankAndUpiController;

  final TextEditingController upiIdController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    updateBankAndUpiController = Get.isRegistered<UpdateBankAndUpiController>()
        ? Get.find<UpdateBankAndUpiController>()
        : Get.put(UpdateBankAndUpiController());

    _setInitialUpiDetails();
  }

  /// Set existing UPI ID.
  void _setInitialUpiDetails() {
    upiIdController.text = widget.account?.upiId?.toString() ?? '';
  }

  @override
  void dispose() {
    upiIdController.dispose();
    super.dispose();
  }

  /// Validate and update UPI ID.
  Future<void> _updateUpi() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final bool isUpdated = await updateBankAndUpiController.updateUpiMethod(
        accountid: widget.accountId,
        upiId: upiIdController.text.trim(),
      );

      if (!mounted) return;

      if (isUpdated) {
        CustomToast.showSuccess('UPI ID updated successfully');
        Navigator.pop(context, true);
      }
    } catch (error) {
      if (!mounted) return;

      CustomToast.showError('Failed to update UPI ID: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Validate UPI ID.
  String? _validateUpiId(String? value) {
    final upiId = value?.trim() ?? '';

    if (upiId.isEmpty) {
      return 'Please enter UPI ID';
    }

    if (upiId.contains(' ')) {
      return 'UPI ID cannot contain spaces';
    }

    if (upiId.length < 6) {
      return 'UPI ID is too short';
    }

    final parts = upiId.split('@');

    if (parts.length != 2 || parts[0].isEmpty || parts[1].isEmpty) {
      return 'Please enter a valid UPI ID';
    }

    if (!RegExp(r'^[a-zA-Z0-9._-]+$').hasMatch(parts[0])) {
      return 'Invalid UPI ID format';
    }

    if (!RegExp(r'^[a-zA-Z0-9.-]+$').hasMatch(parts[1])) {
      return 'Invalid UPI ID format';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: ColorsList.scaffoldColor,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0,
        elevation: 0,
        titleSpacing: width * 0.03,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => CustomNavigator.pop(context),
              child: Icon(
                Icons.arrow_back,
                size: width * 0.07,
                color: ColorsList.iconColor,
              ),
            ),
            SizedBox(width: width * 0.035),
            CustomText(
              text: 'Edit UPI',
              textColor: ColorsList.titleTextColor,
              textFontSize: width * 0.05,
              textFontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            left: width * 0.03,
            right: width * 0.03,
            top: width * 0.04,
            bottom: MediaQuery.of(context).viewInsets.bottom + width * 0.04,
          ),
          child: Column(
            children: [
              // UPI Image
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/upi_image.png',
                    width: 300,
                    height: 300,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.account_balance_wallet,
                              size: 100,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'UPI Image',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              SizedBox(height: width * 0.03),

              // Heading
              AppFonts.textPoppins(
                context,
                'Edit UPI ID',
                width * 0.046,
                FontWeight.w600,
                AppColors.black,
                TextAlign.center,
                TextOverflow.ellipsis,
              ),

              SizedBox(height: width * 0.03),

              // UPI ID Field
              AppFormFields.custTextFormOther(
                context: context,
                hintText: 'Example: abcdef@phonepe',
                controller: upiIdController,
                keyboardType: TextInputType.text,
                validator: _validateUpiId,
              ),

              SizedBox(height: width * 0.04),

              // Information Container
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(240, 247, 255, 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.02,
                  vertical: width * 0.02,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomImages.images(
                      'assets/icons/addupiIcon1.png',
                      width * 0.06,
                      width * 0.06,
                    ),
                    SizedBox(width: width * 0.015),
                    Expanded(
                      child: AppFonts.textPoppins(
                        context,
                        "Please enter the UPI details carefully and don't worry, it is 100% safe!",
                        width * 0.026,
                        FontWeight.w500,
                        ColorsList.linksTextColor,
                        TextAlign.start,
                        TextOverflow.visible,
                        maxLines: 3,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: width * 0.1),

              // Update Button
              AppButtons.solid(
                context: context,
                text: _isLoading ? 'Updating...' : 'Update UPI',
                onClicked: _isLoading ? () {} : _updateUpi,
                isFullWidth: true,
                backgroundColor: _isLoading
                    ? AppColors.mediumGray
                    : AppColors.primaryRed,
                textColor: AppColors.white,
                fontSize: width * 0.045,
                height: width * 0.140,
                radius: 12.0,
              ),

              SizedBox(height: width * 0.02),

              // Cancel Button
              AppButtons.solid(
                context: context,
                text: 'Cancel',
                onClicked: _isLoading
                    ? () {}
                    : () => CustomNavigator.pop(context),
                isFullWidth: true,
                backgroundColor: AppColors.lightGray,
                textColor: AppColors.mediumGray,
                fontSize: width * 0.045,
                height: width * 0.140,
                radius: 12.0,
              ),

              SizedBox(height: width * 0.1),
            ],
          ),
        ),
      ),
    );
  }
}
