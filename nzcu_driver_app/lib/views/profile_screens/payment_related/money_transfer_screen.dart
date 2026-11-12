import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/profile_controllers/get_bank_accounts_controller.dart';
import 'package:nzcu_driver/controllers/profile_controllers/payments_withdraw_controller.dart';
import 'package:nzcu_driver/controllers/profile_controllers/wallet_controller.dart';
import 'package:nzcu_driver/controllers/profile_controllers/update_bank_and_upi_controller.dart';

import 'package:nzcu_driver/modals/profile_modals/get_bank_accounts_response.dart';

import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_images.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

import 'package:nzcu_driver/views/profile_screens/payment_related/add_bank.dart';
import 'package:nzcu_driver/views/profile_screens/payment_related/add_upi.dart';
import 'package:nzcu_driver/views/profile_screens/payment_related/edit_bank_account.dart';
import 'package:nzcu_driver/views/profile_screens/payment_related/edit_upi.dart';

class MoneyTransferScreen extends StatefulWidget {
  const MoneyTransferScreen({super.key});

  @override
  State<MoneyTransferScreen> createState() => _MoneyTransferScreenState();
}

class _MoneyTransferScreenState extends State<MoneyTransferScreen> {
  late final GetBankAccountsController getBankAccountsController;
  late final PaymentsWithdrawController paymentsWithdrawController;
  late final WalletController walletController;
  late final UpdateBankAndUpiController updateBankAndUpiController;

  final TextEditingController amountController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final ScrollController _bankScrollController = ScrollController();
  final ScrollController _upiScrollController = ScrollController();

  String? selectedAccountId;
  String? selectedAccountType;

  bool _isDeletingBank = false;
  bool _isDeletingUpi = false;
  String? _deletingItemId;

  @override
  void initState() {
    super.initState();

    getBankAccountsController = Get.isRegistered<GetBankAccountsController>()
        ? Get.find<GetBankAccountsController>()
        : Get.put(GetBankAccountsController());

    paymentsWithdrawController = Get.isRegistered<PaymentsWithdrawController>()
        ? Get.find<PaymentsWithdrawController>()
        : Get.put(PaymentsWithdrawController());

    walletController = Get.isRegistered<WalletController>()
        ? Get.find<WalletController>()
        : Get.put(WalletController());

    updateBankAndUpiController = Get.isRegistered<UpdateBankAndUpiController>()
        ? Get.find<UpdateBankAndUpiController>()
        : Get.put(UpdateBankAndUpiController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        getBankAccountsController.bankdetailsMdethod();
      }
    });
  }

  @override
  void dispose() {
    amountController.dispose();
    _bankScrollController.dispose();
    _upiScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: ColorsList.scaffoldColor,
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBar(width),
      body: Obx(() {
        if (getBankAccountsController.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primaryRed),
          );
        }

        final accounts =
            getBankAccountsController.driveridresponse.value?.data ?? [];

        final bankAccounts = accounts
            .where((account) => account.type == 'BankAccount')
            .toList();

        final upiAccounts = accounts
            .where((account) => account.type == 'UPI')
            .toList();

        return Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: width * .03,
              vertical: width * .04,
            ),
            children: [
              _buildWalletBalance(width),
              SizedBox(height: 20),
              _buildAmountField(width),
              SizedBox(height: width * .03),
              _buildSectionTitle(width, 'Deposit to'),
              SizedBox(height: width * .02),
              if (getBankAccountsController.errorMessage.value.isNotEmpty)
                _buildErrorMessage(width)
              else ...[
                _buildBankSection(width, bankAccounts),
                SizedBox(height: width * .04),
                if (upiAccounts.isNotEmpty)
                  _buildUpiSection(width, upiAccounts),
                SizedBox(height: width * .1),
                _buildTransferButton(width, accounts),
              ],
            ],
          ),
        );
      }),
    );
  }

  PreferredSizeWidget _buildAppBar(double width) {
    return AppBar(
      backgroundColor: ColorsList.scaffoldColor,
      automaticallyImplyLeading: false,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      titleSpacing: width * .03,
      title: Row(
        children: [
          GestureDetector(
            onTap: () => CustomNavigator.pop(context),
            child: Icon(
              Icons.arrow_back,
              size: width * .07,
              color: ColorsList.iconColor,
            ),
          ),
          SizedBox(width: width * .035),
          CustomText(
            text: 'Money Transfer',
            textColor: ColorsList.titleTextColor,
            textFontSize: width * .05,
            textFontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }

  Widget _buildWalletBalance(double width) {
    return Column(
          children: [
            Obx(() {
              final balance =
                  walletController.walletResponse.value?.data?.availableBalance
                      ?.toStringAsFixed(2) ??
                  '0.00';

              return AppFonts.textPoppins(
                context,
                '₹$balance',
                width * .1,
                FontWeight.w600,
                const Color(0xFF27C840),
                TextAlign.center,
                TextOverflow.visible,
              );
            }),
            AppFonts.textPoppins(
              context,
              'Total amount to be transferred',
              width * .030,
              FontWeight.w500,
              Colors.grey,
              TextAlign.center,
              TextOverflow.visible,
            ),
          ],
        )
        .animate()
        .fade(duration: 820.ms, curve: Curves.easeInOut)
        .scale(begin: const Offset(.95, .95), end: const Offset(1, 1));
  }

  Widget _buildAmountField(double width) {
    return Container(
          width: width,
          padding: EdgeInsets.all(width * .04),
          decoration: BoxDecoration(
            color: AppColors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: .2),
                spreadRadius: 2,
                blurRadius: 3,
              ),
            ],
            borderRadius: BorderRadius.circular(width * .03),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFonts.textPoppins(
                context,
                'Enter Amount',
                width * .04,
                FontWeight.w600,
                AppColors.black,
                TextAlign.left,
                TextOverflow.ellipsis,
              ),
              SizedBox(height: width * .02),
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.currency_rupee,
                    color: AppColors.primaryRed,
                    size: width * .05,
                  ),
                  hintText: '0',
                  hintStyle: TextStyle(
                    fontSize: width * .04,
                    color: AppColors.mediumGray,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(width * .02),
                    borderSide: BorderSide(color: AppColors.lightGray),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(width * .02),
                    borderSide: BorderSide(color: AppColors.lightGray),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(width * .02),
                    borderSide: BorderSide(
                      color: AppColors.primaryRed,
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');

                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an amount';
                  }

                  if (amount == null || !amount.isFinite) {
                    return 'Please enter a valid amount';
                  }

                  if (amount <= 0) {
                    return 'Amount must be greater than 0';
                  }

                  return null;
                },
              ),
            ],
          ),
        )
        .animate()
        .fade(duration: 820.ms, curve: Curves.easeInOut)
        .scale(begin: const Offset(.95, .95), end: const Offset(1, 1));
  }

  Widget _buildSectionTitle(double width, String title) {
    return AppFonts.textPoppins(
      context,
      title,
      width * .043,
      FontWeight.w600,
      AppColors.black,
      TextAlign.left,
      TextOverflow.ellipsis,
    );
  }

  Widget _buildErrorMessage(double width) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width * .05,
        vertical: width * .03,
      ),
      child: AppFonts.textPoppins(
        context,
        getBankAccountsController.errorMessage.value,
        width * .04,
        FontWeight.w500,
        AppColors.black,
        TextAlign.center,
        TextOverflow.visible,
      ),
    );
  }

  Widget _buildBankSection(double width, List<BankAccount> bankAccounts) {
    return _buildAccountSection(
      width: width,
      title: 'Bank Details',
      imagePath: 'assets/icons/addBank1.png',
      accounts: bankAccounts,
      accountType: 'BankAccount',
      emptyMessage: 'No bank accounts added yet.',
      scrollController: _bankScrollController,
      maxHeight: width * .32,
      onAdd: _addBankAccount,
    );
  }

  Widget _buildUpiSection(double width, List<BankAccount> upiAccounts) {
    return _buildAccountSection(
      width: width,
      title: 'UPI Details',
      imagePath: 'assets/icons/addUpi1.png',
      accounts: upiAccounts,
      accountType: 'UPI',
      scrollController: _upiScrollController,
      maxHeight: width * .22,
      onAdd: _addUpiAccount,
    );
  }

  Widget _buildAccountSection({
    required double width,
    required String title,
    required String imagePath,
    required List<BankAccount> accounts,
    required String accountType,
    required ScrollController scrollController,
    required double maxHeight,
    required VoidCallback onAdd,
    String? emptyMessage,
  }) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: .2),
            spreadRadius: 2,
            blurRadius: 3,
          ),
        ],
        borderRadius: BorderRadius.circular(width * .03),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: width * .04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: width * .04),
              child: Row(
                children: [
                  CustomImages.images(imagePath, width * .05, width * .05),
                  SizedBox(width: width * .02),
                  AppFonts.textPoppins(
                    context,
                    title,
                    width * .04,
                    FontWeight.w400,
                    AppColors.black,
                    TextAlign.left,
                    TextOverflow.ellipsis,
                  ),
                  Spacer(),
                  InkWell(
                    onTap: onAdd,
                    child: AppFonts.textPoppins(
                      context,
                      'ADD NEW',
                      width * .035,
                      FontWeight.w500,
                      ColorsList.linksTextColor,
                      TextAlign.left,
                      TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: width * .02),
            if (accounts.isEmpty && emptyMessage != null)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * .07,
                  vertical: width * .02,
                ),
                child: AppFonts.textPoppins(
                  context,
                  emptyMessage,
                  width * .032,
                  FontWeight.w400,
                  AppColors.mediumGray,
                  TextAlign.left,
                  TextOverflow.ellipsis,
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: RawScrollbar(
                  controller: scrollController,
                  thumbVisibility: true,
                  thickness: 4,
                  radius: const Radius.circular(8),
                  thumbColor: AppColors.primaryRed.withValues(alpha: .5),
                  child: ListView.separated(
                    controller: scrollController,
                    padding: EdgeInsets.zero,
                    physics: const BouncingScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: accounts.length,
                    separatorBuilder: (context, index) => Divider(
                      color: AppColors.lightGray,
                      height: width * .04,
                      indent: width * .07,
                      endIndent: width * .04,
                    ),
                    itemBuilder: (context, index) {
                      return _buildAccountItem(
                        width,
                        accounts[index],
                        accountType,
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountItem(
    double width,
    BankAccount account,
    String accountType,
  ) {
    final isBank = accountType == 'BankAccount';
    final isSelected =
        selectedAccountId == account.id && selectedAccountType == accountType;

    final isDeleting =
        _deletingItemId == account.id &&
        (isBank ? _isDeletingBank : _isDeletingUpi);

    return GestureDetector(
      onTap: isDeleting
          ? null
          : () {
              setState(() {
                if (isSelected) {
                  selectedAccountId = null;
                  selectedAccountType = null;
                } else {
                  selectedAccountId = account.id;
                  selectedAccountType = accountType;
                }
              });
            },
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: width * .04,
          vertical: width * .01,
        ),
        padding: EdgeInsets.all(width * .03),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryRed.withValues(alpha: .05)
              : AppColors.white,
          borderRadius: BorderRadius.circular(width * .02),
          border: Border.all(
            color: isSelected ? AppColors.primaryRed : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildAccountDetails(width, account, isBank, isSelected),
            ),
            _buildAccountActions(width, account, isBank, isDeleting),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountDetails(
    double width,
    BankAccount account,
    bool isBank,
    bool isSelected,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: AppFonts.textPoppins(
                context,
                account.accountHolderName ?? 'N/A',
                width * .032,
                FontWeight.w500,
                isSelected ? AppColors.primaryRed : AppColors.black,
                TextAlign.left,
                TextOverflow.ellipsis,
              ),
            ),
            if (isSelected) ...[
              SizedBox(width: width * .02),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width * .02,
                  vertical: width * .005,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryRed.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: AppFonts.textPoppins(
                  context,
                  'Selected',
                  width * .025,
                  FontWeight.w500,
                  AppColors.primaryRed,
                  TextAlign.center,
                  TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: width * .005),
        if (isBank) ...[
          _accountText(width, account.bankName ?? 'N/A'),
          SizedBox(height: width * .005),
          _accountText(width, 'IFSC: ${account.ifscCode ?? 'N/A'}'),
          SizedBox(height: width * .005),
          _accountText(width, _maskAccountNumber(account.accountNumber)),
        ] else
          _accountText(width, account.upiId ?? 'N/A'),
      ],
    );
  }

  Widget _accountText(double width, String value) {
    return AppFonts.textPoppins(
      context,
      value,
      width * .030,
      FontWeight.w400,
      AppColors.darkGray,
      TextAlign.left,
      TextOverflow.ellipsis,
    );
  }

  Widget _buildAccountActions(
    double width,
    BankAccount account,
    bool isBank,
    bool isDeleting,
  ) {
    return Row(
      children: [
        InkWell(
          onTap: isDeleting ? null : () => _editAccount(account, isBank),
          child: Container(
            padding: EdgeInsets.all(width * .02),
            decoration: BoxDecoration(
              color: AppColors.primaryRed.withValues(alpha: .1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.edit,
              size: width * .04,
              color: isDeleting ? AppColors.mediumGray : AppColors.primaryRed,
            ),
          ),
        ),
        SizedBox(width: 5),
        InkWell(
          onTap: isDeleting
              ? null
              : () {
                  if (isBank) {
                    _deleteBankAccount(account, account.id);
                  } else {
                    _deleteUpi(account, account.id);
                  }
                },
          child: Container(
            padding: EdgeInsets.all(width * .02),
            decoration: BoxDecoration(
              color: isDeleting
                  ? AppColors.lightGray
                  : Colors.red.withValues(alpha: .1),
              shape: BoxShape.circle,
            ),
            child: isDeleting
                ? SizedBox(
                    width: width * .04,
                    height: width * .04,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.red,
                    ),
                  )
                : Icon(Icons.delete, size: width * .04, color: Colors.red),
          ),
        ),
      ],
    );
  }

  Future<void> _addBankAccount() async {
    final result = await Get.to(() => AddBank());

    if (!mounted || result != true) return;

    await getBankAccountsController.bankdetailsMdethod();

    if (!mounted) return;

    setState(() {
      selectedAccountId = null;
      selectedAccountType = null;
    });
  }

  Future<void> _addUpiAccount() async {
    final result = await Get.to(() => AddUpi());

    if (!mounted || result != true) return;

    await getBankAccountsController.bankdetailsMdethod();

    if (!mounted) return;

    setState(() {
      selectedAccountId = null;
      selectedAccountType = null;
    });
  }

  Future<void> _editAccount(BankAccount account, bool isBank) async {
    final result = await Get.to(
      () => isBank
          ? EditBank(account: account, accountId: account.id)
          : EditUpi(account: account, accountId: account.id),
    );

    if (result == true && mounted) {
      await getBankAccountsController.bankdetailsMdethod();
    }
  }

  Widget _buildTransferButton(double width, List<BankAccount> accounts) {
    return AppButtons.solid(
      context: context,
      text: 'Transfer',
      onClicked: () {
        if (!_formKey.currentState!.validate()) return;

        if (accounts.isEmpty) {
          _showMessage(
            'Please add a bank account or UPI ID first',
            isError: true,
          );
          return;
        }

        if (selectedAccountId == null || selectedAccountType == null) {
          _showMessage(
            'Please select a bank account or UPI ID to transfer to',
            isError: true,
          );
          return;
        }

        final selectedAccount = accounts.firstWhereOrNull(
          (account) =>
              account.id == selectedAccountId &&
              account.type == selectedAccountType,
        );

        if (selectedAccount == null) {
          _showMessage(
            'Selected account is no longer available. Please select again.',
            isError: true,
          );
          setState(() {
            selectedAccountId = null;
            selectedAccountType = null;
          });
          return;
        }

        _showTransferConfirmationDialog(
          context,
          width,
          selectedAccount,
          amountController.text.trim(),
        );
      },
      isFullWidth: true,
      backgroundColor: AppColors.primaryRed,
      textColor: AppColors.white,
      fontSize: width * .045,
      height: width * .140,
      radius: 12,
    );
  }

  void _showTransferConfirmationDialog(
    BuildContext context,
    double width,
    BankAccount selectedAccount,
    String amount,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                selectedAccount.type == 'UPI'
                    ? Icons.payment
                    : Icons.account_balance,
                color: AppColors.primaryRed,
              ),
              SizedBox(width: width * .02),
              AppFonts.textPoppins(
                dialogContext,
                'Confirm Transfer',
                width * .04,
                FontWeight.w600,
                AppColors.black,
                TextAlign.left,
                TextOverflow.ellipsis,
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppFonts.textPoppins(
                dialogContext,
                'Are you sure you want to transfer ₹$amount to:',
                width * .032,
                FontWeight.w500,
                AppColors.darkGray,
                TextAlign.left,
                TextOverflow.visible,
              ),
              SizedBox(height: width * .02),
              Container(
                padding: EdgeInsets.all(width * .03),
                decoration: BoxDecoration(
                  color: AppColors.lightGray.withValues(alpha: .3),
                  borderRadius: BorderRadius.circular(width * .02),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppFonts.textPoppins(
                      dialogContext,
                      selectedAccount.accountHolderName ?? 'N/A',
                      width * .034,
                      FontWeight.w600,
                      AppColors.black,
                      TextAlign.left,
                      TextOverflow.ellipsis,
                    ),
                    SizedBox(height: width * .005),
                    if (selectedAccount.type == 'UPI')
                      AppFonts.textPoppins(
                        dialogContext,
                        'UPI ID: ${selectedAccount.upiId ?? 'N/A'}',
                        width * .030,
                        FontWeight.w500,
                        AppColors.darkGray,
                        TextAlign.left,
                        TextOverflow.ellipsis,
                      )
                    else ...[
                      AppFonts.textPoppins(
                        dialogContext,
                        selectedAccount.bankName ?? 'N/A',
                        width * .030,
                        FontWeight.w500,
                        AppColors.darkGray,
                        TextAlign.left,
                        TextOverflow.ellipsis,
                      ),
                      SizedBox(height: width * .005),
                      AppFonts.textPoppins(
                        dialogContext,
                        'Account: ${_maskAccountNumber(selectedAccount.accountNumber)}',
                        width * .030,
                        FontWeight.w500,
                        AppColors.darkGray,
                        TextAlign.left,
                        TextOverflow.ellipsis,
                      ),
                      SizedBox(height: width * .005),
                      AppFonts.textPoppins(
                        dialogContext,
                        'IFSC: ${selectedAccount.ifscCode ?? 'N/A'}',
                        width * .030,
                        FontWeight.w500,
                        AppColors.darkGray,
                        TextAlign.left,
                        TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: width * .02),
              AppFonts.textPoppins(
                dialogContext,
                'Note: This action cannot be undone.',
                width * .028,
                FontWeight.w400,
                AppColors.mediumGray,
                TextAlign.left,
                TextOverflow.visible,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: AppFonts.textPoppins(
                dialogContext,
                'Cancel',
                width * .035,
                FontWeight.w500,
                AppColors.darkGray,
                TextAlign.center,
                TextOverflow.ellipsis,
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);

                AppLogger.d('=== Transfer Details ===');
                AppLogger.d('Selected Account ID: ${selectedAccount.id}');
                AppLogger.d('Account Type: ${selectedAccount.type}');
                AppLogger.d('Amount: $amount');
                AppLogger.d(
                  'Account Holder: ${selectedAccount.accountHolderName}',
                );

                if (selectedAccount.type == 'UPI') {
                  AppLogger.d('UPI ID: ${selectedAccount.upiId}');
                } else {
                  AppLogger.d('Bank Name: ${selectedAccount.bankName}');
                  AppLogger.d(
                    'Account Number: ${selectedAccount.accountNumber}',
                  );
                  AppLogger.d('IFSC Code: ${selectedAccount.ifscCode}');
                }

                AppLogger.d('========================');

                paymentsWithdrawController.withdrawalMethod(
                  bankAccountId: selectedAccount.id,
                  amount: amount,
                );
              },
              child: AppFonts.textPoppins(
                dialogContext,
                'Confirm Transfer',
                width * .035,
                FontWeight.w500,
                AppColors.white,
                TextAlign.center,
                TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      },
    );
  }

  String _maskAccountNumber(String? accountNumber) {
    if (accountNumber == null || accountNumber.isEmpty) {
      return 'N/A';
    }

    if (accountNumber.length <= 4) {
      return accountNumber;
    }

    final maskedPart = '*' * (accountNumber.length - 4);
    final lastFour = accountNumber.substring(accountNumber.length - 4);

    return '$maskedPart$lastFour';
  }

  Future<void> _deleteBankAccount(
    BankAccount account,
    String? accountId,
  ) async {
    if (accountId == null || accountId.isEmpty) return;

    final confirmed = await _showDeleteConfirmation(
      title: 'Delete Bank Account',
      message: 'Are you sure you want to delete this bank account?',
      details: [
        account.accountHolderName ?? 'N/A',
        account.bankName ?? 'N/A',
        _maskAccountNumber(account.accountNumber),
      ],
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isDeletingBank = true;
      _deletingItemId = accountId;
    });

    try {
      AppLogger.d('Deleting Bank Account: $accountId');

      await updateBankAndUpiController.deleteBankUpiMethod(
        accountid: accountId,
      );

      if (!mounted) return;

      _clearSelectionAfterDelete(accountId);

      await getBankAccountsController.bankdetailsMdethod();

      if (!mounted) return;

      _showMessage('Bank account deletion request completed', isError: false);
    } catch (error, stackTrace) {
      AppLogger.d('Error deleting bank account: $error');
      AppLogger.d(stackTrace.toString());

      if (mounted) {
        _showMessage('Failed to delete bank account: $error', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeletingBank = false;
          _deletingItemId = null;
        });
      }
    }
  }

  Future<void> _deleteUpi(BankAccount account, String? accountId) async {
    if (accountId == null || accountId.isEmpty) return;

    final confirmed = await _showDeleteConfirmation(
      title: 'Delete UPI ID',
      message: 'Are you sure you want to delete this UPI ID?',
      details: [account.upiId ?? 'N/A'],
      isUpi: true,
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isDeletingUpi = true;
      _deletingItemId = accountId;
    });

    try {
      AppLogger.d('Deleting UPI: $accountId');

      await updateBankAndUpiController.deleteBankUpiMethod(
        accountid: accountId,
      );

      if (!mounted) return;

      _clearSelectionAfterDelete(accountId);

      await getBankAccountsController.bankdetailsMdethod();

      if (!mounted) return;

      _showMessage('UPI deletion request completed', isError: false);
    } catch (error, stackTrace) {
      AppLogger.d('Error deleting UPI: $error');
      AppLogger.d(stackTrace.toString());

      if (mounted) {
        _showMessage('Failed to delete UPI ID: $error', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeletingUpi = false;
          _deletingItemId = null;
        });
      }
    }
  }

  Future<bool?> _showDeleteConfirmation({
    required String title,
    required String message,
    required List<String> details,
    bool isUpi = false,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final width = MediaQuery.of(dialogContext).size.width;

        return AlertDialog(
          title: Text(
            title,
            style: TextStyle(
              fontSize: width * .05,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: TextStyle(fontSize: width * .04)),
              SizedBox(height: width * .03),
              Container(
                padding: EdgeInsets.all(width * .03),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withValues(alpha: .3)),
                ),
                child: isUpi
                    ? Row(
                        children: [
                          Icon(
                            Icons.payment,
                            color: Colors.red,
                            size: width * .05,
                          ),
                          SizedBox(width: width * .02),
                          Expanded(
                            child: Text(
                              details.first,
                              style: TextStyle(
                                fontSize: width * .045,
                                fontWeight: FontWeight.w600,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: details
                            .map(
                              (detail) => Padding(
                                padding: EdgeInsets.only(bottom: width * .01),
                                child: Text(
                                  detail,
                                  style: TextStyle(
                                    fontSize: width * .035,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
              SizedBox(height: width * .02),
              Text(
                'This action cannot be undone.',
                style: TextStyle(
                  fontSize: width * .035,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: width * .04,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                'Delete',
                style: TextStyle(
                  fontSize: width * .04,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _clearSelectionAfterDelete(String accountId) {
    if (selectedAccountId == accountId) {
      setState(() {
        selectedAccountId = null;
        selectedAccountType = null;
      });
    }
  }

  void _showMessage(String message, {required bool isError}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }
}
