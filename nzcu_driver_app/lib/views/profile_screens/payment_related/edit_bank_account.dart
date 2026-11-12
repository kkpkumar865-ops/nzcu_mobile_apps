import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/home_controllers/controllers.dart';
import 'package:nzcu_driver/controllers/profile_controllers/update_bank_and_upi_controller.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/form_field.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class EditBank extends StatefulWidget {
  final dynamic account;
  final dynamic accountId;

  const EditBank({super.key, required this.account, required this.accountId});

  @override
  State<EditBank> createState() => _EditBankState();
}

class _EditBankState extends State<EditBank> {
  late final Controllers controllers;
  late final UpdateBankAndUpiController updateBankAndUpiController;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController confirmAccountNumberController =
      TextEditingController();
  final TextEditingController ifscController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    controllers = Get.find<Controllers>();

    updateBankAndUpiController = Get.isRegistered<UpdateBankAndUpiController>()
        ? Get.find<UpdateBankAndUpiController>()
        : Get.put(UpdateBankAndUpiController());

    _setInitialBankDetails();
  }

  /// Fill existing bank details in the form.
  void _setInitialBankDetails() {
    final account = widget.account;

    if (account == null) return;

    nameController.text = account.accountHolderName?.toString() ?? '';
    accountNumberController.text = account.accountNumber?.toString() ?? '';
    confirmAccountNumberController.text =
        account.accountNumber?.toString() ?? '';
    ifscController.text = account.ifscCode?.toString() ?? '';
    bankNameController.text = account.bankName?.toString() ?? '';
  }

  @override
  void dispose() {
    controllers.addBankAccoundButtonController.value = false;

    nameController.dispose();
    accountNumberController.dispose();
    confirmAccountNumberController.dispose();
    ifscController.dispose();
    bankNameController.dispose();

    super.dispose();
  }

  /// Validate and update bank account.
  Future<void> _updateBankAccount() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) return;

    final accountNumber = accountNumberController.text.trim();
    final confirmAccountNumber = confirmAccountNumberController.text.trim();

    if (accountNumber != confirmAccountNumber) {
      CustomToast.showError('Account numbers do not match');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final bool isUpdated = await updateBankAndUpiController.updateBankMethod(
        accountid: widget.accountId,
        accountHolderName: nameController.text.trim(),
        accountNumber: accountNumber,
        bankName: bankNameController.text.trim(),
        ifscCode: ifscController.text.trim().toUpperCase(),
      );

      if (!mounted) return;

      if (isUpdated) {
        CustomToast.showSuccess('Bank account updated successfully');

        Navigator.pop(context, true);
      }
    } catch (error) {
      if (!mounted) return;

      CustomToast.showError('Failed to update bank account: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Account holder name validator.
  String? _validateAccountHolderName(String? value) {
    final name = value?.trim() ?? '';

    if (name.isEmpty) {
      return 'Please enter account holder name';
    }

    if (name.length < 3) {
      return 'Name is too short';
    }

    return null;
  }

  /// Bank account number validator.
  String? _validateAccountNumber(String? value) {
    final accountNumber = value?.trim() ?? '';

    if (accountNumber.isEmpty) {
      return 'Please enter account number';
    }

    if (!RegExp(r'^\d{9,18}$').hasMatch(accountNumber)) {
      return 'Account number should contain 9-18 digits';
    }

    return null;
  }

  /// Confirm account number validator.
  String? _validateConfirmAccountNumber(String? value) {
    final confirmNumber = value?.trim() ?? '';

    if (confirmNumber.isEmpty) {
      return 'Please confirm account number';
    }

    if (confirmNumber != accountNumberController.text.trim()) {
      return 'Account numbers do not match';
    }

    return null;
  }

  /// IFSC code validator.
  String? _validateIfscCode(String? value) {
    final ifsc = value?.trim().toUpperCase() ?? '';

    if (ifsc.isEmpty) {
      return 'Please enter IFSC code';
    }

    if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(ifsc)) {
      return 'Please enter a valid IFSC code';
    }

    return null;
  }

  /// Bank name validator.
  String? _validateBankName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter bank name';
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
              text: 'Edit Bank Account',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFonts.textPoppins(
                context,
                'Bank Account Details',
                width * 0.046,
                FontWeight.w600,
                AppColors.black,
                TextAlign.left,
                TextOverflow.ellipsis,
              ),

              SizedBox(height: width * 0.04),

              // Account Holder Name
              _buildLabel(context, 'Account Holder Name', width),

              AppFormFields.custTextFormOther(
                context: context,
                hintText: 'Enter account holder name',
                controller: nameController,
                validator: _validateAccountHolderName,
              ),

              SizedBox(height: width * 0.04),

              // Bank Account Number
              _buildLabel(context, 'Bank Account Number', width),

              AppFormFields.custTextFormOther(
                context: context,
                hintText: 'Enter account number',
                controller: accountNumberController,
                keyboardType: TextInputType.number,
                validator: _validateAccountNumber,
              ),

              SizedBox(height: width * 0.04),

              // Confirm Account Number
              _buildLabel(context, 'Confirm Account Number', width),

              AppFormFields.custTextFormOther(
                context: context,
                hintText: 'Re-enter account number',
                controller: confirmAccountNumberController,
                keyboardType: TextInputType.number,
                validator: _validateConfirmAccountNumber,
              ),

              SizedBox(height: width * 0.04),

              // IFSC Code
              _buildLabel(context, 'IFSC Code', width),

              AppFormFields.custTextFormOther(
                context: context,
                hintText: 'Enter IFSC code',
                controller: ifscController,
                validator: _validateIfscCode,
              ),

              SizedBox(height: width * 0.04),

              // Bank Name
              _buildLabel(context, 'Bank Name', width),

              AppFormFields.custTextFormOther(
                context: context,
                hintText: 'Enter bank name',
                controller: bankNameController,
                validator: _validateBankName,
              ),

              SizedBox(height: width * 0.08),

              // Update Button
              SizedBox(
                width: double.infinity,
                height: width * 0.140,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan.shade300,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: _isLoading ? null : _updateBankAccount,
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Update Bank Account',
                          style: TextStyle(
                            fontSize: width * 0.045,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              SizedBox(height: width * 0.02),

              // Cancel Button
              SizedBox(
                width: double.infinity,
                height: width * 0.140,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade600,
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: width * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              SizedBox(height: width * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  /// Common form label.
  Widget _buildLabel(BuildContext context, String label, double width) {
    return Padding(
      padding: EdgeInsets.only(bottom: width * 0.01),
      child: AppFonts.textPoppins(
        context,
        label,
        width * 0.035,
        FontWeight.w500,
        AppColors.black,
        TextAlign.left,
        TextOverflow.ellipsis,
      ),
    );
  }
}
