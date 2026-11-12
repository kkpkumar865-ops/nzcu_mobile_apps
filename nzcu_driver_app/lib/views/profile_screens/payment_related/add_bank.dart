import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/home_controllers/controllers.dart';
import 'package:nzcu_driver/controllers/profile_controllers/bank_account_add_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/form_field.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class AddBank extends StatefulWidget {
  const AddBank({super.key});

  @override
  State<AddBank> createState() => _AddBankState();
}

class _AddBankState extends State<AddBank> {
  final Controllers controllers = Get.find<Controllers>();

  final BankAccountAddController bankAccountAddController =
      Get.find<BankAccountAddController>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController confirmAccountNumberController =
      TextEditingController();
  final TextEditingController ifscController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    accountNumberController.dispose();
    confirmAccountNumberController.dispose();
    ifscController.dispose();
    bankNameController.dispose();

    controllers.addBankAccoundButtonController.value = false;

    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _submitBankAccount() {
    if (bankAccountAddController.isLoading.value) return;

    final accountHolderName = nameController.text.trim();
    final accountNumber = accountNumberController.text.trim();
    final confirmAccountNumber = confirmAccountNumberController.text.trim();
    final bankName = bankNameController.text.trim();
    final ifscCode = ifscController.text.trim().toUpperCase();

    if (accountHolderName.isEmpty ||
        accountNumber.isEmpty ||
        confirmAccountNumber.isEmpty ||
        bankName.isEmpty ||
        ifscCode.isEmpty) {
      _showMessage('Please fill in all bank account details.');
      return;
    }

    if (accountNumber != confirmAccountNumber) {
      _showMessage('Bank account numbers do not match.');
      return;
    }

    bankAccountAddController.addBankAccountMethod(
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      bankName: bankName,
      ifscCode: ifscCode,
      type: 'BankAccount',
      context: context,
    );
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
              text: 'Add a Bank Account',
              textColor: ColorsList.titleTextColor,
              textFontSize: w * 0.05,
              textFontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(
          left: w * 0.03,
          right: w * 0.03,
          top: w * 0.04,
          bottom: MediaQuery.of(context).viewInsets.bottom + w * 0.04,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppFonts.textPoppins(
              context,
              'Bank Account Details',
              w * 0.046,
              FontWeight.w600,
              AppColors.black,
              TextAlign.left,
              TextOverflow.ellipsis,
            ),
            SizedBox(height: w * 0.04),

            AppFonts.textPoppins(
              context,
              'Account Holder Name',
              w * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.left,
              TextOverflow.ellipsis,
            ),
            SizedBox(height: w * 0.01),
            AppFormFields.custTextFormOther(
              context: context,
              hintText: 'Enter account holder name',
              controller: nameController,
            ),

            SizedBox(height: w * 0.04),

            AppFonts.textPoppins(
              context,
              'Bank Account Number',
              w * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.left,
              TextOverflow.ellipsis,
            ),
            SizedBox(height: w * 0.01),
            AppFormFields.custTextFormOther(
              context: context,
              hintText: 'Enter account number',
              controller: accountNumberController,
              keyboardType: TextInputType.number,
            ),

            SizedBox(height: w * 0.04),

            AppFonts.textPoppins(
              context,
              'Confirm Account Number',
              w * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.left,
              TextOverflow.ellipsis,
            ),
            SizedBox(height: w * 0.01),
            AppFormFields.custTextFormOther(
              context: context,
              hintText: 'Confirm account number',
              controller: confirmAccountNumberController,
              keyboardType: TextInputType.number,
            ),

            SizedBox(height: w * 0.04),

            AppFonts.textPoppins(
              context,
              'IFSC Code',
              w * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.left,
              TextOverflow.ellipsis,
            ),
            SizedBox(height: w * 0.01),
            AppFormFields.custTextFormOther(
              context: context,
              hintText: 'Enter IFSC code',
              controller: ifscController,
            ),

            SizedBox(height: w * 0.04),

            AppFonts.textPoppins(
              context,
              'Bank Name',
              w * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.left,
              TextOverflow.ellipsis,
            ),
            SizedBox(height: w * 0.01),
            AppFormFields.custTextFormOther(
              context: context,
              hintText: 'Enter bank name',
              controller: bankNameController,
            ),

            SizedBox(height: w * 0.08),

            Obx(
              () => SizedBox(
                width: double.infinity,
                height: w * 0.14,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan.shade300,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.cyan.shade200,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: bankAccountAddController.isLoading.value
                      ? null
                      : _submitBankAccount,
                  child: bankAccountAddController.isLoading.value
                      ? SizedBox(
                          height: w * 0.06,
                          width: w * 0.06,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Confirm',
                          style: TextStyle(
                            fontSize: w * 0.045,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
