import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/profile_controllers/bank_account_add_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/form_field.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class AddUpi extends StatefulWidget {
  const AddUpi({super.key});

  @override
  State<AddUpi> createState() => _AddUpiState();
}

class _AddUpiState extends State<AddUpi> {
  final BankAccountAddController bankAccountAddController =
      Get.find<BankAccountAddController>();

  final TextEditingController upiIdController = TextEditingController();

  @override
  void dispose() {
    upiIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: ColorsList.scaffoldColor,
        automaticallyImplyLeading: false,
        scrolledUnderElevation: 0,
        elevation: 0,
        titleSpacing: w * 0.03,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => CustomNavigator.pop(context),
              child: Icon(
                Icons.arrow_back,
                size: w * 0.07,
                color: ColorsList.iconColor,
              ),
            ),
            SizedBox(width: w * 0.035),
            CustomText(
              text: 'Add UPI',
              textColor: ColorsList.titleTextColor,
              textFontSize: w * 0.05,
              textFontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          w * 0.03,
          w * 0.04,
          w * 0.03,
          MediaQuery.of(context).viewInsets.bottom + w * 0.04,
        ),
        child: Column(
          children: [
            Image.asset(
              'assets/images/upi_image.png',
              width: w * 0.75,
              height: w * 0.75,
              fit: BoxFit.contain,
            ),

            AppFonts.textPoppins(
              context,
              'UPI ID',
              w * 0.046,
              FontWeight.w600,
              AppColors.black,
              TextAlign.center,
              TextOverflow.ellipsis,
            ),

            Padding(
              padding: EdgeInsets.only(top: w * 0.03, bottom: w * 0.02),
              child: AppFormFields.custTextFormOther(
                context: context,
                hintText: 'Example: abcdef@phonepe',
                controller: upiIdController,
                keyboardType: TextInputType.text,
              ),
            ),

            Container(
              width: double.infinity,
              color: const Color.fromRGBO(240, 247, 255, 1),
              padding: EdgeInsets.symmetric(
                horizontal: w * 0.02,
                vertical: w * 0.02,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomImages.images(
                    'assets/icons/addupiIcon1.png',
                    w * 0.06,
                    w * 0.06,
                  ),
                  SizedBox(width: w * 0.015),
                  Expanded(
                    child: AppFonts.textPoppins(
                      context,
                      'Please enter the UPI details carefully and don’t worry, it is 100% safe!',
                      w * 0.026,
                      FontWeight.w500,
                      ColorsList.linksTextColor,
                      TextAlign.start,
                      TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: w * 0.25),

            AppButtons.solid(
              context: context,
              text: 'Update',
              onClicked: () {
                bankAccountAddController.addBankAccountMethod(
                  bankName: '',
                  accountNumber: '',
                  accountHolderName: '',
                  ifscCode: '',
                  type: 'UPI',
                  upiId: upiIdController.text.trim(),
                  context: context,
                );
              },
              isFullWidth: true,
              backgroundColor: Colors.cyan.shade300,
              textColor: AppColors.white,
              fontSize: w * 0.045,
              height: w * 0.14,
              radius: 12.0,
            ),

            SizedBox(height: w * 0.1),
          ],
        ),
      ),
    );
  }
}
