import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:nzcu_driver/controllers/profile_controllers/add_money_wallet_controller.dart';
import 'package:nzcu_driver/controllers/promo_code_controller/get_promo_code_controller.dart';
import 'package:nzcu_driver/modals/profile_modals/get_promo_code_data.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class AddMoney extends StatefulWidget {
  const AddMoney({super.key});

  @override
  State<AddMoney> createState() => _AddMoneyState();
}

class _AddMoneyState extends State<AddMoney> {
  final TextEditingController _amountController = TextEditingController();

  final AddMoneyWalletController addMoneyWalletController = Get.put(
    AddMoneyWalletController(),
  );

  final GetPromoCodeController getPromoCodeController = Get.put(
    GetPromoCodeController(),
  );

  Datum? _selectedPromoCode;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    getPromoCodeController.getPromoCode();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  bool get _isPromoEligible {
    if (_selectedPromoCode == null) return false;

    final amount = double.tryParse(_amountController.text) ?? 0;
    final minimumAmount = _selectedPromoCode!.minAmount?.toDouble() ?? 0;

    return amount > 0 && amount >= minimumAmount;
  }

  double _getEnteredAmount() {
    return double.tryParse(_amountController.text) ?? 0;
  }

  void _selectPromoCode(Datum promoCode) {
    setState(() {
      _selectedPromoCode = _selectedPromoCode?.id == promoCode.id
          ? null
          : promoCode;
    });
  }

  void _unselectPromoCode() {
    setState(() {
      _selectedPromoCode = null;
    });
  }

  double _calculateDiscount(double amount) {
    final promoCode = _selectedPromoCode;

    if (promoCode == null || amount <= 0 || !_isPromoEligible) {
      return 0;
    }

    double discount = 0;

    if (promoCode.flatDiscountAmount != null) {
      discount = promoCode.flatDiscountAmount!.toDouble();
    } else if (promoCode.discountInPercentage != null) {
      discount = amount * (promoCode.discountInPercentage!.toDouble() / 100);

      if (promoCode.maxDiscountAmount != null) {
        final maximumDiscount = promoCode.maxDiscountAmount!.toDouble();

        if (discount > maximumDiscount) {
          discount = maximumDiscount;
        }
      }
    }

    return discount.clamp(0.0, amount).toDouble();
  }

  double _getFinalAmount(double amount) {
    return (amount - _calculateDiscount(amount)).clamp(0.0, amount).toDouble();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy').format(date);
  }

  String _getPayButtonText() {
    final amount = _getEnteredAmount();

    if (_amountController.text.trim().isEmpty) {
      return 'Pay';
    }

    if (amount <= 0 || !amount.isFinite) {
      return 'Pay';
    }

    return 'Pay ₹${_getFinalAmount(amount).toStringAsFixed(2)}';
  }

  Future<void> _submitPayment() async {
    if (_isSubmitting) return;

    final amountText = _amountController.text.trim();
    final amount = double.tryParse(amountText);

    if (amountText.isEmpty || amount == null || !amount.isFinite) {
      CustomToast.showError('Please enter a valid amount');
      return;
    }

    if (amount <= 0) {
      CustomToast.showError('Amount must be greater than zero');
      return;
    }

    if (_selectedPromoCode != null && !_isPromoEligible) {
      final minimumAmount = _selectedPromoCode!.minAmount?.toDouble() ?? 0;

      CustomToast.showError(
        'Minimum amount for this promo is ₹${minimumAmount.toStringAsFixed(0)}',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await addMoneyWalletController.addWalletMethod(
        amount: amountText,
        promoCodeId: _selectedPromoCode?.id,
      );
    } catch (e) {
      CustomToast.showError('Unable to process payment. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _buildSelectedPromoCodeWidget(double width) {
    final promoCode = _selectedPromoCode;

    if (promoCode == null) {
      return const SizedBox.shrink();
    }

    final amount = _getEnteredAmount();
    final isEligible = _isPromoEligible;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: width * 0.05,
        vertical: width * 0.02,
      ),
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: ColorsList.mainAppColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorsList.mainAppColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_offer,
                color: ColorsList.mainAppColor,
                size: width * 0.05,
              ),
              SizedBox(width: width * 0.02),
              Expanded(
                child: AppFonts.textPoppins(
                  context,
                  promoCode.code ?? 'PROMO',
                  width * 0.04,
                  FontWeight.w600,
                  ColorsList.mainAppColor,
                  TextAlign.start,
                  TextOverflow.ellipsis,
                ),
              ),
              InkWell(
                onTap: _unselectPromoCode,
                child: Container(
                  padding: EdgeInsets.all(width * 0.02),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: width * 0.04,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: width * 0.02),
          if (promoCode.discountInPercentage != null)
            AppFonts.textPoppins(
              context,
              '${promoCode.discountInPercentage}% discount',
              width * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.ellipsis,
            ),
          if (promoCode.flatDiscountAmount != null)
            AppFonts.textPoppins(
              context,
              '₹${promoCode.flatDiscountAmount} discount',
              width * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.start,
              TextOverflow.ellipsis,
            ),
          SizedBox(height: width * 0.01),
          if (!isEligible)
            AppFonts.textPoppins(
              context,
              'Enter minimum amount of ₹${promoCode.minAmount ?? 0} to apply this promo.',
              width * 0.032,
              FontWeight.w500,
              Colors.red,
              TextAlign.start,
              TextOverflow.visible,
              maxLines: 2,
            )
          else if (amount > 0)
            _buildDiscountCalculation(width),
        ],
      ),
    );
  }

  Widget _buildDiscountCalculation(double width) {
    final amount = _getEnteredAmount();

    if (amount <= 0 || !_isPromoEligible) {
      return const SizedBox.shrink();
    }

    final discount = _calculateDiscount(amount);
    final finalAmount = _getFinalAmount(amount);

    return Column(
      children: [
        Divider(color: Colors.grey[300]),
        SizedBox(height: width * 0.01),
        _buildAmountRow(
          'Original Amount',
          '₹${amount.toStringAsFixed(2)}',
          width,
        ),
        SizedBox(height: width * 0.008),
        _buildAmountRow(
          'Discount',
          '- ₹${discount.toStringAsFixed(2)}',
          width,
          valueColor: Colors.green,
        ),
        SizedBox(height: width * 0.008),
        _buildAmountRow(
          'Final Amount',
          '₹${finalAmount.toStringAsFixed(2)}',
          width,
          isBold: true,
          valueColor: ColorsList.mainAppColor,
        ),
      ],
    );
  }

  Widget _buildAmountRow(
    String title,
    String value,
    double width, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppFonts.textPoppins(
          context,
          title,
          width * 0.034,
          isBold ? FontWeight.w600 : FontWeight.w400,
          AppColors.mediumGray,
          TextAlign.start,
          TextOverflow.ellipsis,
        ),
        AppFonts.textPoppins(
          context,
          value,
          width * 0.034,
          isBold ? FontWeight.w600 : FontWeight.w500,
          valueColor ?? AppColors.black,
          TextAlign.start,
          TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildPromoCodeCard(Datum promoCode, double width) {
    final isSelected = _selectedPromoCode?.id == promoCode.id;

    String discountText = '';

    if (promoCode.discountInPercentage != null) {
      discountText = '${promoCode.discountInPercentage}% off';

      if (promoCode.maxDiscountAmount != null) {
        discountText += ' up to ₹${promoCode.maxDiscountAmount}';
      }
    } else if (promoCode.flatDiscountAmount != null) {
      discountText = '₹${promoCode.flatDiscountAmount} off';
    }

    return InkWell(
      onTap: () => _selectPromoCode(promoCode),
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: width * 0.03,
          vertical: width * 0.02,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorsList.mainAppColor.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? ColorsList.mainAppColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(width * 0.04),
          child: Row(
            children: [
              Container(
                width: width * 0.12,
                height: width * 0.12,
                decoration: BoxDecoration(
                  color: ColorsList.mainAppColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.local_offer_outlined,
                  color: ColorsList.mainAppColor,
                  size: width * 0.06,
                ),
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppFonts.textPoppins(
                            context,
                            promoCode.code ?? 'PROMO',
                            width * 0.04,
                            FontWeight.w600,
                            AppColors.black,
                            TextAlign.start,
                            TextOverflow.ellipsis,
                          ),
                        ),
                        if (discountText.isNotEmpty)
                          Flexible(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: width * 0.03,
                                vertical: width * 0.01,
                              ),
                              decoration: BoxDecoration(
                                color: ColorsList.mainAppColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: AppFonts.textPoppins(
                                context,
                                discountText,
                                width * 0.03,
                                FontWeight.w600,
                                ColorsList.mainAppColor,
                                TextAlign.center,
                                TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: width * 0.01),
                    if (promoCode.description != null &&
                        promoCode.description!.isNotEmpty)
                      AppFonts.textPoppins(
                        context,
                        promoCode.description!,
                        width * 0.032,
                        FontWeight.w400,
                        AppColors.mediumGray,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    SizedBox(height: width * 0.01),
                    if (promoCode.minAmount != null)
                      AppFonts.textPoppins(
                        context,
                        'Min. order: ₹${promoCode.minAmount}',
                        width * 0.03,
                        FontWeight.w500,
                        ColorsList.mainAppColor,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                    SizedBox(height: width * 0.01),
                    if (promoCode.expiryDate != null)
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: width * 0.035,
                            color: AppColors.mediumGray,
                          ),
                          SizedBox(width: width * 0.01),
                          Expanded(
                            child: AppFonts.textPoppins(
                              context,
                              'Valid until ${_formatDate(promoCode.expiryDate)}',
                              width * 0.03,
                              FontWeight.w500,
                              AppColors.mediumGray,
                              TextAlign.start,
                              TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: ColorsList.mainAppColor,
                  size: width * 0.06,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoCodeList(double width) {
    return Column(
      children: [
        _buildSelectedPromoCodeWidget(width),
        if (_selectedPromoCode == null)
          Obx(() {
            final promoData = getPromoCodeController.cashResponse.value;

            if (getPromoCodeController.isLoading.value) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: width * 0.05),
                  child: CircularProgressIndicator(
                    color: ColorsList.mainAppColor,
                  ),
                ),
              );
            }

            if (getPromoCodeController.errorMessage.value.isNotEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(width * 0.05),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: width * 0.1,
                      ),
                      SizedBox(height: width * 0.03),
                      AppFonts.textPoppins(
                        context,
                        'Failed to load promo codes',
                        width * 0.04,
                        FontWeight.w500,
                        Colors.red,
                        TextAlign.center,
                        TextOverflow.ellipsis,
                      ),
                      SizedBox(height: width * 0.02),
                      AppFonts.textPoppins(
                        context,
                        getPromoCodeController.errorMessage.value,
                        width * 0.032,
                        FontWeight.w400,
                        AppColors.mediumGray,
                        TextAlign.center,
                        TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      TextButton(
                        onPressed: getPromoCodeController.getPromoCode,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (promoData?.data == null || promoData!.data!.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: width * 0.05),
                  child: Column(
                    children: [
                      Icon(
                        Icons.local_offer_outlined,
                        color: AppColors.mediumGray,
                        size: width * 0.1,
                      ),
                      SizedBox(height: width * 0.03),
                      AppFonts.textPoppins(
                        context,
                        'No promo codes available',
                        width * 0.04,
                        FontWeight.w500,
                        AppColors.mediumGray,
                        TextAlign.center,
                        TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }

            final promoCodes = promoData.data!;

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.05,
                    vertical: width * 0.02,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppFonts.textPoppins(
                        context,
                        'Available Promo Codes',
                        width * 0.04,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                      AppFonts.textPoppins(
                        context,
                        '${promoCodes.length} available',
                        width * 0.032,
                        FontWeight.w500,
                        AppColors.mediumGray,
                        TextAlign.start,
                        TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                ...promoCodes.map(
                  (promoCode) => _buildPromoCodeCard(promoCode, width),
                ),
              ],
            );
          }),
      ],
    );
  }

  Widget _amountChip(String text, int value) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        setState(() {
          _amountController.text = value.toString();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F7F7),
          border: Border.all(color: Colors.black),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(double width) {
    return AppBar(
      backgroundColor: ColorsList.scaffoldColor,
      automaticallyImplyLeading: false,
      elevation: 0,
      scrolledUnderElevation: 0,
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
            text: 'Add Money',
            textColor: ColorsList.titleTextColor,
            textFontSize: width * 0.05,
            textFontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBar(width),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + width * 0.08,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: width * 0.04),
            SizedBox(
              width: width * 0.9,
              child: Padding(
                padding: EdgeInsets.only(left: width * 0.05),
                child: AppFonts.textPoppins(
                  context,
                  'Maintain minimum balance to continue accepting rides.',
                  width * 0.037,
                  FontWeight.w400,
                  AppColors.black,
                  TextAlign.left,
                  TextOverflow.visible,
                  maxLines: 2,
                ),
              ),
            ),
            SizedBox(height: width * 0.05),
            SizedBox(
              width: width * 0.8,
              child: Padding(
                padding: EdgeInsets.only(left: width * 0.05),
                child: AppFonts.textPoppins(
                  context,
                  'Add Money to wallet',
                  width * 0.037,
                  FontWeight.w500,
                  AppColors.black,
                  TextAlign.left,
                  TextOverflow.visible,
                  maxLines: 2,
                ),
              ),
            ),
            SizedBox(height: width * 0.02),
            SizedBox(
              height: width * 0.14,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                child: TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: AppColors.black),
                  decoration: InputDecoration(
                    hintText: 'Enter amount',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.black),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: width * 0.03),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _amountChip('+100', 100),
                const SizedBox(width: 12),
                _amountChip('+500', 500),
                const SizedBox(width: 12),
                _amountChip('+1000', 1000),
              ],
            ),
            SizedBox(height: width * 0.06),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: width * 0.02),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.05),
                    child: AppFonts.textPoppins(
                      context,
                      'Apply Promo Code',
                      width * 0.045,
                      FontWeight.w600,
                      const Color(0xFF414141),
                      TextAlign.start,
                      TextOverflow.visible,
                    ),
                  ),
                  SizedBox(height: width * 0.02),
                  _buildPromoCodeList(width),
                ],
              ),
            ),
            SizedBox(height: width * 0.05),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.06),
              child: AppButtons.solid(
                context: context,
                text: _isSubmitting ? 'Please wait...' : _getPayButtonText(),
                onClicked: _submitPayment,
                isFullWidth: true,
                backgroundColor: _amountController.text.trim().isNotEmpty
                    ? ColorsList.mainAppColor
                    : const Color(0xFFE0E4E7),
                textColor: _amountController.text.trim().isNotEmpty
                    ? AppColors.white
                    : AppColors.mediumGray,
                fontSize: width * 0.045,
                height: width * 0.14,
                radius: 12,
              ),
            ),
            SizedBox(height: width * 0.03),
          ],
        ),
      ),
    );
  }
}
