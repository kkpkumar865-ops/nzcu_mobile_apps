import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nzcu_user/controller/wallet/transaction_controller.dart';
import 'package:nzcu_user/models/transaction_model.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/with_animations/navigator.dart';

class TransactionsHistoryScreen extends StatefulWidget {
  const TransactionsHistoryScreen({super.key});

  @override
  State<TransactionsHistoryScreen> createState() =>
      _TransactionsHistoryScreenState();
}

class _TransactionsHistoryScreenState extends State<TransactionsHistoryScreen> {
  final controller = Get.put(TransactionController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    controller.fetchTransactions();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Triggers [fetchNextPage] when the user scrolls within 200px of the bottom.
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      controller.fetchNextPage();
    }
  }

  String _formatTime(String isoString) {
    try {
      final date = DateTime.parse(isoString).toLocal();
      return DateFormat('hh:mm a').format(date);
    } catch (_) {
      return "";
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
        scrolledUnderElevation: 0,
        elevation: 0,
        titleSpacing: w * .03,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                CustomNavigator.pop(context);
              },
              child: Icon(
                Icons.arrow_back,
                size: w * .07,
                color: AppColors.black,
              ),
            ),
            SizedBox(width: w * .035),
            AppFonts.textPoppins(
              context,
              "Transactions",
              w * .05,
              FontWeight.w500,
              const Color.fromRGBO(36, 39, 49, 1),
              TextAlign.start,
              TextOverflow.visible,
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryblue),
          );
        }

        if (controller.transactions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/images/notransection.png", width: w * 0.5),
                SizedBox(height: w * 0.05),
                AppFonts.textPoppins(
                  context,
                  "No Transactions Found",
                  w * .045,
                  FontWeight.w600,
                  AppColors.black,
                  TextAlign.center,
                  TextOverflow.visible,
                ),
                SizedBox(height: w * 0.02),
                AppFonts.textPoppins(
                  context,
                  "You don't have any recent transactions.",
                  w * .035,
                  FontWeight.w400,
                  AppColors.mediumGray,
                  TextAlign.center,
                  TextOverflow.visible,
                ),
              ],
            ),
          );
        }

        final grouped = controller.groupedTransactions;
        final dates = grouped.keys.toList();

        return RefreshIndicator(
          onRefresh: () => controller.fetchTransactions(),
          color: AppColors.primaryblue,
          child: ListView.builder(
            controller: _scrollController,
            // +1 for the bottom loading indicator
            itemCount: dates.length + 1,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              // Bottom loading / end-of-list indicator
              if (index == dates.length) {
                return _buildBottomIndicator(w);
              }

              String date = dates[index];
              List<TransactionModel> txns = grouped[date]!;

              return Padding(
                padding: EdgeInsets.symmetric(
                  vertical: w * .02,
                  horizontal: w * .03,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: w * .03),
                      child: AppFonts.textPoppins(
                        context,
                        date,
                        w * 0.037,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.center,
                        TextOverflow.visible,
                      ),
                    ),
                    ...txns.map((txn) {
                      bool isCredit = txn.type?.toLowerCase() == 'credit';
                      bool isPending = txn.status?.toLowerCase() == 'pending';
                      return Container(
                            margin: EdgeInsets.only(bottom: w * .035),
                            width: w,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.2),
                                  blurRadius: 1,
                                ),
                              ],
                              borderRadius: BorderRadius.circular(w * 0.03),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: w * .025,
                                horizontal: w * .04,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: w * .055,
                                    backgroundColor: isPending
                                        ? AppColors.lightYellow
                                        : AppColors.white,
                                    child: Image.asset(
                                      isCredit
                                          ? "assets/icons/credit.png"
                                          : "assets/icons/debit.png",
                                      width: w * .079,
                                      color: isPending
                                          ? AppColors.yellow
                                          : null,
                                    ),
                                  ),
                                  SizedBox(width: w * .02),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppFonts.textPoppins(
                                          context,
                                          txn.title ?? "Transaction",
                                          w * 0.037,
                                          FontWeight.w600,
                                          AppColors.black,
                                          TextAlign.start,
                                          TextOverflow.ellipsis,
                                        ),
                                        Row(
                                          children: [
                                            AppFonts.textPoppins(
                                              context,
                                              _formatTime(
                                                txn.createdAt ?? "",
                                              ),
                                              w * 0.03,
                                              FontWeight.w500,
                                              AppColors.mediumGray,
                                              TextAlign.start,
                                              TextOverflow.visible,
                                            ),
                                            if (isPending) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      AppColors.lightYellow,
                                                  borderRadius:
                                                      BorderRadius.circular(4),
                                                ),
                                                child: AppFonts.textPoppins(
                                                  context,
                                                  "Pending",
                                                  w * 0.022,
                                                  FontWeight.w600,
                                                  AppColors.yellow,
                                                  TextAlign.center,
                                                  TextOverflow.visible,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: w * .02),
                                  AppFonts.textPoppins(
                                    context,
                                    "${isCredit ? '+' : '-'}\u20b9${(txn.amount ?? 0).toStringAsFixed(2)}",
                                    w * 0.042,
                                    FontWeight.w600,
                                    isPending
                                        ? AppColors.yellow
                                        : (isCredit
                                              ? AppColors.green
                                              : AppColors.primaryRed2),
                                    TextAlign.end,
                                    TextOverflow.visible,
                                  ),
                                ],
                              ),
                            ),
                          )
                          .animate()
                          .fade(duration: 820.ms, curve: Curves.easeInOut)
                          .scale(
                            begin: const Offset(0.95, 0.95),
                            end: const Offset(1, 1),
                          );
                    }),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }

  /// Builds the bottom indicator shown after the last date group.
  ///
  /// Shows a spinner while loading more, or a subtle "end" label when
  /// all pages have been fetched.
  Widget _buildBottomIndicator(double w) {
    return Obx(() {
      if (controller.isLoadingMore.value) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: w * .06),
          child: const Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primaryblue,
              ),
            ),
          ),
        );
      }

      if (!controller.hasMorePages.value &&
          controller.transactions.isNotEmpty) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: w * .06),
          child: Center(
            child: AppFonts.textPoppins(
              context,
              "You're all caught up!",
              w * .033,
              FontWeight.w400,
              AppColors.mediumGray,
              TextAlign.center,
              TextOverflow.visible,
            ),
          ),
        );
      }

      return const SizedBox.shrink();
    });
  }
}
