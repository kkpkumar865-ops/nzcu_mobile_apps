import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import 'package:nzcu_driver/controllers/profile_controllers/transaction_controller.dart';
import 'package:nzcu_driver/modals/profile_modals/transactions_response.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/custom_text.dart';
import 'package:nzcu_driver/utilities/widgets/navigator.dart';

class Transactions extends StatefulWidget {
  const Transactions({super.key});

  @override
  State<Transactions> createState() => _TransactionsState();
}

class _TransactionsState extends State<Transactions> {
  final TransactionController transactionController =
      Get.find<TransactionController>();

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    transactionController.transactionsMethod();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 200) {
      transactionController.loadMoreTransactions();
    }
  }

  DateTime _toLocal(DateTime date) => date.toLocal();

  bool _isToday(DateTime date) {
    return DateUtils.isSameDay(date, DateTime.now());
  }

  bool _isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return DateUtils.isSameDay(date, yesterday);
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date not available';

    final localDate = _toLocal(date);

    if (_isToday(localDate)) {
      return 'Today at ${DateFormat('hh:mm a').format(localDate)}';
    }

    if (_isYesterday(localDate)) {
      return 'Yesterday at ${DateFormat('hh:mm a').format(localDate)}';
    }

    return DateFormat('dd MMM yyyy, hh:mm a').format(localDate);
  }

  String _getDateKey(DateTime date) {
    final localDate = _toLocal(date);

    if (_isToday(localDate)) return 'Today';
    if (_isYesterday(localDate)) return 'Yesterday';

    return DateFormat('dd MMM yyyy').format(localDate);
  }

  String _getTransactionIcon(String? type, String? category) {
    final transactionType = type?.toLowerCase();
    final transactionCategory = category?.toLowerCase();

    if (transactionType == 'debit') {
      return 'assets/icons/dline.png';
    }

    if (transactionType == 'credit') {
      return 'assets/icons/dplus.png';
    }

    switch (transactionCategory) {
      case 'ride':
        return 'assets/icons/ride.png';
      case 'withdrawal':
        return 'assets/icons/withdrawal.png';
      case 'bonus':
        return 'assets/icons/bonus.png';
      case 'penalty':
        return 'assets/icons/penalty.png';
      default:
        return 'assets/icons/dline.png';
    }
  }

  String _getTransactionTitle(
    String? title,
    String? type,
    String? description,
  ) {
    final transactionTitle = title?.trim() ?? '';

    if (transactionTitle.isNotEmpty) {
      return transactionTitle;
    }

    final transactionDescription = description?.trim() ?? '';

    if (transactionDescription.isNotEmpty) {
      if (transactionDescription.length > 30) {
        return '${transactionDescription.substring(0, 30)}...';
      }

      return transactionDescription;
    }

    switch (type?.toLowerCase()) {
      case 'debit':
        return 'Money Deducted';
      case 'credit':
        return 'Money Added';
      default:
        return 'Transaction';
    }
  }

  Map<String, List<TransactionData>> _groupTransactionsByDate(
    List<TransactionData> transactions,
  ) {
    final Map<String, List<TransactionData>> grouped = {};

    for (final transaction in transactions) {
      final date = transaction.createdAt;

      if (date == null) continue;

      final dateKey = _getDateKey(date);

      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(transaction);
    }

    for (final list in grouped.values) {
      list.sort((a, b) {
        final dateA = a.createdAt;
        final dateB = b.createdAt;

        if (dateA == null || dateB == null) return 0;

        return dateB.compareTo(dateA);
      });
    }

    return grouped;
  }

  List<MapEntry<String, List<TransactionData>>> _getSortedGroups(
    Map<String, List<TransactionData>> grouped,
  ) {
    final entries = grouped.entries.toList();

    entries.sort((a, b) {
      final dateA = a.value.first.createdAt;
      final dateB = b.value.first.createdAt;

      if (dateA == null || dateB == null) return 0;

      return dateB.compareTo(dateA);
    });

    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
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
              text: 'Transactions',
              textColor: ColorsList.titleTextColor,
              textFontSize: w * 0.05,
              textFontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (transactionController.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: ColorsList.mainButtonColor),
          );
        }

        if (transactionController.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.06),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: w * 0.15, color: Colors.red),
                  SizedBox(height: w * 0.05),
                  Text(
                    transactionController.errorMessage.value,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: w * 0.04, color: Colors.red),
                  ),
                  SizedBox(height: w * 0.05),
                  ElevatedButton(
                    onPressed: transactionController.isLoading.value
                        ? null
                        : () => transactionController.transactionsMethod(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorsList.mainButtonColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(w * 0.03),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * 0.05,
                        vertical: w * 0.03,
                      ),
                      child: Text(
                        'Retry',
                        style: TextStyle(
                          fontSize: w * 0.04,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final transactions = transactionController.allTransactions;

        if (transactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: w * 0.2,
                  color: Colors.grey.withValues(alpha: 0.5),
                ),
                SizedBox(height: w * 0.05),
                Text(
                  'No transactions found',
                  style: TextStyle(
                    fontSize: w * 0.05,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                SizedBox(height: w * 0.02),
                Text(
                  'Your transactions will appear here',
                  style: TextStyle(
                    fontSize: w * 0.035,
                    color: AppColors.mediumGray,
                  ),
                ),
              ],
            ),
          );
        }

        final groupedTransactions = _groupTransactionsByDate(transactions);

        final sortedGroups = _getSortedGroups(groupedTransactions);

        return RefreshIndicator(
          onRefresh: () => transactionController.transactionsMethod(),
          color: ColorsList.mainButtonColor,
          child: ListView.builder(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: w * 0.02),
            itemCount: sortedGroups.length + 1,
            itemBuilder: (context, dateIndex) {
              if (dateIndex == sortedGroups.length) {
                return Obx(() {
                  if (transactionController.isLoadingMore.value) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: w * 0.05),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: ColorsList.mainButtonColor,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  }

                  if (!transactionController.hasMorePages) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: w * 0.04),
                      child: Center(
                        child: Text(
                          'No more transactions',
                          style: TextStyle(
                            fontSize: w * 0.035,
                            color: AppColors.mediumGray,
                          ),
                        ),
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                });
              }

              final group = sortedGroups[dateIndex];
              final dateKey = group.key;
              final transactionsForDate = group.value;

              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.03,
                  vertical: w * 0.01,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: w * 0.02),
                      child: AppFonts.textPoppins(
                        context,
                        dateKey,
                        w * 0.04,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.left,
                        TextOverflow.visible,
                      ),
                    ),
                    ListView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: transactionsForDate.length,
                      itemBuilder: (context, index) {
                        final transaction = transactionsForDate[index];

                        final transactionStatus = transaction.status
                            ?.toLowerCase();
                        final transactionType = transaction.type?.toLowerCase();

                        final isPending = transactionStatus == 'pending';
                        final isDebit = transactionType == 'debit';

                        final Color amountColor;
                        final Color iconColor;
                        final Color iconBgColor;

                        if (isPending) {
                          amountColor = Colors.orange;
                          iconColor = Colors.orange;
                          iconBgColor = Colors.orange.withValues(alpha: 0.1);
                        } else if (isDebit) {
                          amountColor = AppColors.primaryRed2;
                          iconColor = Colors.red;
                          iconBgColor = Colors.red.withValues(alpha: 0.1);
                        } else {
                          amountColor = Colors.green;
                          iconColor = Colors.green;
                          iconBgColor = Colors.green.withValues(alpha: 0.1);
                        }

                        final amountPrefix = isDebit ? '-₹' : '+₹';
                        final amount = transaction.amount ?? 0;

                        final description =
                            transaction.description?.trim() ?? '';
                        final title = transaction.title?.trim() ?? '';

                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: w * 0.01),
                          child:
                              Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: isPending
                                          ? Colors.orange.withValues(
                                              alpha: 0.03,
                                            )
                                          : AppColors.white,
                                      border: isPending
                                          ? Border.all(
                                              color: Colors.orange.withValues(
                                                alpha: 0.3,
                                              ),
                                            )
                                          : null,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withValues(
                                            alpha: 0.2,
                                          ),
                                          blurRadius: 1,
                                        ),
                                      ],
                                      borderRadius: BorderRadius.circular(
                                        w * 0.03,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: w * 0.025,
                                        horizontal: w * 0.04,
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: w * 0.055,
                                            backgroundColor: iconBgColor,
                                            child: isPending
                                                ? Icon(
                                                    Icons.access_time_rounded,
                                                    color: iconColor,
                                                    size: w * 0.055,
                                                  )
                                                : Image.asset(
                                                    _getTransactionIcon(
                                                      transaction.type,
                                                      transaction.category,
                                                    ),
                                                    width: w * 0.055,
                                                    color: iconColor,
                                                    errorBuilder:
                                                        (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) {
                                                          return Icon(
                                                            isDebit
                                                                ? Icons
                                                                      .arrow_downward
                                                                : Icons
                                                                      .arrow_upward,
                                                            color: iconColor,
                                                            size: w * 0.055,
                                                          );
                                                        },
                                                  ),
                                          ),
                                          SizedBox(width: w * 0.02),
                                          Expanded(
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                AppFonts.textPoppins(
                                                  context,
                                                  _getTransactionTitle(
                                                    transaction.title,
                                                    transaction.type,
                                                    transaction.description,
                                                  ),
                                                  w * 0.037,
                                                  FontWeight.w600,
                                                  AppColors.black,
                                                  TextAlign.left,
                                                  TextOverflow.ellipsis,
                                                ),
                                                if (description.isNotEmpty &&
                                                    title.isEmpty)
                                                  AppFonts.textPoppins(
                                                    context,
                                                    description,
                                                    w * 0.03,
                                                    FontWeight.w400,
                                                    AppColors.mediumGray,
                                                    TextAlign.left,
                                                    TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                  ),
                                                SizedBox(height: w * 0.01),
                                                Wrap(
                                                  crossAxisAlignment:
                                                      WrapCrossAlignment.center,
                                                  spacing: w * 0.02,
                                                  children: [
                                                    AppFonts.textPoppins(
                                                      context,
                                                      _formatDate(
                                                        transaction.createdAt,
                                                      ),
                                                      w * 0.03,
                                                      FontWeight.w500,
                                                      AppColors.mediumGray,
                                                      TextAlign.left,
                                                      TextOverflow.ellipsis,
                                                    ),
                                                    if (isPending)
                                                      Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal:
                                                                  w * 0.018,
                                                              vertical:
                                                                  w * 0.005,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: Colors.orange
                                                              .withValues(
                                                                alpha: 0.1,
                                                              ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                w * 0.01,
                                                              ),
                                                        ),
                                                        child:
                                                            AppFonts.textPoppins(
                                                              context,
                                                              'Pending',
                                                              w * 0.025,
                                                              FontWeight.w600,
                                                              Colors.orange,
                                                              TextAlign.center,
                                                              TextOverflow
                                                                  .visible,
                                                            ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(width: w * 0.02),
                                          AppFonts.textPoppins(
                                            context,
                                            '$amountPrefix${amount.toStringAsFixed(2)}',
                                            w * 0.045,
                                            FontWeight.w600,
                                            amountColor,
                                            TextAlign.right,
                                            TextOverflow.visible,
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .animate()
                                  .fade(
                                    duration: 820.ms,
                                    curve: Curves.easeInOut,
                                  )
                                  .scale(
                                    begin: const Offset(0.95, 0.95),
                                    end: const Offset(1, 1),
                                  ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
