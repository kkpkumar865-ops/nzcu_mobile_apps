import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';

import 'package:nzcu_driver/controllers/home_controllers/controllers.dart';
import 'package:nzcu_driver/services/apiservices/earnings_service.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';

class Earnings extends StatefulWidget {
  const Earnings({super.key});

  @override
  State<Earnings> createState() => _EarningsState();
}

class _EarningsState extends State<Earnings> {
  late final ButtonController controller;
  late final PageController _pageController;

  late Future<Map<String, dynamic>> earningsReportFuture;
  late Future<List<dynamic>> rideHistoryFuture;

  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  static const List<String> _periods = ['today', 'weekly', 'monthly'];

  static const List<String> _periodLabels = ['Today', 'Weekly', 'Monthly'];

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<ButtonController>()
        ? Get.find<ButtonController>()
        : Get.put(ButtonController());

    _pageController = PageController(initialPage: 0);

    controller.selectedIndex.value = 0;
    _loadData(0, notify: false);
  }

  void _loadData(int pageIndex, {bool notify = true}) {
    if (pageIndex < 0 || pageIndex >= _periods.length) {
      return;
    }

    final period = _periods[pageIndex];

    if (notify && !mounted) return;

    if (notify) {
      setState(() {
        earningsReportFuture = EarningsService.getEarningReport(period);
        rideHistoryFuture = EarningsService.getRideHistory();
      });
    } else {
      earningsReportFuture = EarningsService.getEarningReport(period);
      rideHistoryFuture = EarningsService.getRideHistory();
    }

    AppLogger.d('Earnings data requested for: $period');
  }

  void _selectPeriod(int index) {
    if (index < 0 || index >= _periods.length) return;

    if (controller.selectedIndex.value == index) {
      _loadData(index);
      return;
    }

    controller.selectedIndex.value = index;

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _refreshData() async {
    final selectedIndex = controller.selectedIndex.value;

    _loadData(selectedIndex);

    try {
      await Future.wait<Object?>([earningsReportFuture, rideHistoryFuture]);
    } catch (error) {
      AppLogger.d('Earnings refresh error: $error');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _infoCard({
    required String imagePath,
    required String title,
    required String value,
    required Color borderColor,
    required double w,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: w * 0.02, vertical: w * 0.025),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(w * 0.03),
        border: Border.all(color: borderColor.withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: w * 0.14,
            height: w * 0.14,
            child: Center(
              child: Image.asset(
                imagePath,
                width: w * 0.07,
                height: w * 0.07,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey,
                    size: w * 0.06,
                  );
                },
              ),
            ),
          ),
          SizedBox(width: w * 0.01),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: w * 0.028,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: w * 0.01),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: w * 0.036,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard(double w) {
    return Card(
      elevation: 6,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(w * 0.04),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: w * 0.06, horizontal: w * 0.05),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryRed),
        ),
      ),
    );
  }

  Widget _buildErrorCard(double w, int pageIndex) {
    return Card(
      elevation: 6,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(w * 0.04),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: w * 0.06, horizontal: w * 0.05),
        child: Column(
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: w * 0.08),
            SizedBox(height: w * 0.02),
            const Text(
              'Error loading earnings data',
              style: TextStyle(color: Colors.red),
            ),
            SizedBox(height: w * 0.02),
            ElevatedButton(
              onPressed: () => _loadData(pageIndex),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalEarnings(BuildContext context, double w, int pageIndex) {
    return FutureBuilder<Map<String, dynamic>>(
      future: earningsReportFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingCard(w);
        }

        if (snapshot.hasError) {
          return _buildErrorCard(w, pageIndex);
        }

        final data = _earningsAsMap(snapshot.data);
        final earnings = _earningsAsMap(data['earnings']);
        final totalEarning = _earningsDisplayValue(earnings['total']);

        return Card(
              elevation: 6,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(w * 0.04),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: w * 0.06,
                  horizontal: w * 0.05,
                ),
                child: Column(
                  children: [
                    AppFonts.textPoppins(
                      context,
                      'Total Earnings',
                      w * 0.03,
                      FontWeight.w500,
                      AppColors.black,
                      TextAlign.center,
                      TextOverflow.visible,
                    ),
                    SizedBox(height: w * 0.02),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.currency_rupee,
                          color: AppColors.black,
                          size: w * 0.063,
                        ),
                        Flexible(
                          child: AppFonts.textPoppins(
                            context,
                            totalEarning,
                            w * 0.08,
                            FontWeight.bold,
                            AppColors.black,
                            TextAlign.center,
                            TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: w * 0.03),
                    AppFonts.textPoppins(
                      context,
                      EarningsService.getFormattedDate(_periods[pageIndex]),
                      w * 0.04,
                      FontWeight.w500,
                      AppColors.darkGray,
                      TextAlign.center,
                      TextOverflow.visible,
                    ),
                  ],
                ),
              ),
            )
            .animate()
            .fade(duration: 820.ms, curve: Curves.easeInOut)
            .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
      },
    );
  }

  Widget _buildEarningSummary(double w) {
    return FutureBuilder<Map<String, dynamic>>(
      future: earningsReportFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: w * 0.5,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primaryRed),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Unable to load earning summary',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        final data = _earningsAsMap(snapshot.data);
        final earnings = _earningsAsMap(data['earnings']);
        final trips = _earningsAsMap(data['trips']);

        final cashEarnings = _earningsDisplayValue(earnings['cash']);
        final completed = _earningsDisplayValue(trips['completed']);
        final cancelled = _earningsDisplayValue(trips['cancelled']);

        return GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: w * 0.03,
          mainAxisSpacing: w * 0.03,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.4,
          children: [
            _infoCard(
              imagePath: 'assets/images/approval.png',
              title: 'Completed',
              value: completed,
              borderColor: Colors.blue,
              w: w,
            ),
            _infoCard(
              imagePath: 'assets/images/cancelride.png',
              title: 'Cancelled',
              value: cancelled,
              borderColor: Colors.redAccent,
              w: w,
            ),
            FutureBuilder<List<dynamic>>(
              future: rideHistoryFuture,
              builder: (context, historySnapshot) {
                String timeOnline = '0h 0m';

                if (historySnapshot.hasData) {
                  timeOnline = EarningsService.calculateTimeOnline(
                    historySnapshot.data ?? [],
                  );
                }

                return _infoCard(
                  imagePath: 'assets/images/new1.png',
                  title: 'Time Online',
                  value: timeOnline,
                  borderColor: Colors.blueGrey,
                  w: w,
                );
              },
            ),
            _infoCard(
              imagePath: 'assets/images/cruncy.png',
              title: 'In cash',
              value: '₹$cashEarnings',
              borderColor: Colors.orange,
              w: w,
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecentTrips(double w) {
    return FutureBuilder<List<dynamic>>(
      future: rideHistoryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: w * 0.05),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primaryRed),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: w * 0.05),
            child: const Center(
              child: Text(
                'Error loading trips',
                style: TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final trips = snapshot.data ?? [];

        if (trips.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: w * 0.05),
            child: const Center(
              child: Text(
                'No trips available',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        final itemCount = trips.length > 3 ? 3 : trips.length;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            final trip = _earningsAsMap(trips[index]);

            final endLocation = _earningsAsMap(trip['endLocation']);
            final location = _earningsDisplayValue(
              endLocation['address'],
              fallback: 'Unknown location',
            );

            final amount = _earningsDisplayValue(trip['totalFare']);

            final time = _earningsFormatTime(trip['createdAt']);

            return TripTile(amount: '₹$amount', time: time, location: location);
          },
        );
      },
    );
  }

  Widget _buildBanner(double w, double h) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFFEFFCFC),
      height: h * 0.15,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Text(
              'Track your daily and\nweekly earnings in one\nplace.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Image.asset(
            'assets/images/bannerimage.png',
            height: 200,
            width: 100,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(w * 0.30),
        child:
            Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: w * 0.04,
                        vertical: w * 0.02,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: w * 0.01),
                          AppFonts.textPoppins(
                            context,
                            'Earning Report',
                            w * 0.05,
                            FontWeight.w600,
                            AppColors.black,
                            TextAlign.center,
                            TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          SizedBox(height: w * 0.05),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(3, (index) {
                              return Obx(() {
                                final isSelected =
                                    controller.selectedIndex.value == index;

                                return AppButtons.solid(
                                  width: w * 0.28,
                                  context: context,
                                  text: _periodLabels[index],
                                  onClicked: () => _selectPeriod(index),
                                  isFullWidth: false,
                                  backgroundColor: isSelected
                                      ? AppColors.primaryRed
                                      : AppColors.lightGray,
                                  textColor: isSelected
                                      ? AppColors.white
                                      : AppColors.primaryRed,
                                  fontSize: w * 0.035,
                                  height: w * 0.1,
                                  radius: 30,
                                );
                              });
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .animate()
                .fade(duration: 800.ms, curve: Curves.easeInOut)
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1, 1),
                ),
      ),
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: _refreshData,
        color: AppColors.primaryRed,
        backgroundColor: Colors.white,
        strokeWidth: 2,
        displacement: 20,
        child: PageView.builder(
          controller: _pageController,
          itemCount: _periods.length,
          onPageChanged: (index) {
            controller.selectedIndex.value = index;
            _loadData(index);
          },
          itemBuilder: (context, pageIndex) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: w * 0.04,
                  vertical: w * 0.02,
                ),
                child: Column(
                  children: [
                    SizedBox(height: w * 0.02),

                    _buildTotalEarnings(context, w, pageIndex),

                    SizedBox(height: w * 0.04),

                    _buildEarningSummary(w),

                    SizedBox(height: w * 0.04),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppFonts.textPoppins(
                        context,
                        'Recent Trips',
                        w * 0.04,
                        FontWeight.w600,
                        AppColors.black,
                        TextAlign.left,
                        TextOverflow.ellipsis,
                      ),
                    ),

                    SizedBox(height: w * 0.02),

                    _buildRecentTrips(w),

                    SizedBox(height: w * 0.06),

                    _buildBanner(w, h),

                    SizedBox(height: w * 0.04),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Safely converts dynamic API values to a Map.
Map<String, dynamic> _earningsAsMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  return {};
}

// Safely displays API values.
String _earningsDisplayValue(dynamic value, {String fallback = '0'}) {
  if (value == null) return fallback;

  final result = value.toString().trim();

  return result.isEmpty ? fallback : result;
}

// Safely formats API date/time values.
String _earningsFormatTime(dynamic value) {
  if (value == null) return 'N/A';

  final dateString = value.toString().trim();

  if (dateString.isEmpty) return 'N/A';

  final dateTime = DateTime.tryParse(dateString);

  if (dateTime != null) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  if (dateString.contains('T')) {
    final timePart = dateString.split('T').last;

    if (timePart.length >= 5) {
      return timePart.substring(0, 5);
    }
  }

  if (dateString.length >= 5) {
    return dateString.substring(0, 5);
  }

  return 'N/A';
}

// Reusable widget for displaying trip status progress bars.
class TripStatusSection extends StatelessWidget {
  final List<Map<String, dynamic>> tripStatuses;
  final int totalSteps;

  const TripStatusSection({
    super.key,
    required this.tripStatuses,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(w * 0.03),
      ),
      child: Padding(
        padding: EdgeInsets.all(w * 0.04),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppFonts.textPoppins(
              context,
              'Trip Status',
              w * 0.04,
              FontWeight.w600,
              AppColors.black,
              TextAlign.left,
              TextOverflow.ellipsis,
            ),
            SizedBox(height: w * 0.03),
            ...tripStatuses.map((status) {
              final name = status['name']?.toString() ?? 'Unknown';
              final progress = _earningsSafeInt(status['progress']);
              final color = status['color'] is Color
                  ? status['color'] as Color
                  : AppColors.primaryRed;

              final progressValue = totalSteps <= 0
                  ? 0.0
                  : (progress / totalSteps).clamp(0.0, 1.0);

              return Padding(
                padding: EdgeInsets.only(bottom: w * 0.03),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppFonts.textPoppins(
                          context,
                          name,
                          w * 0.035,
                          FontWeight.w500,
                          AppColors.black,
                          TextAlign.left,
                          TextOverflow.visible,
                        ),
                        AppFonts.textPoppins(
                          context,
                          '$progress trips',
                          w * 0.03,
                          FontWeight.w500,
                          AppColors.darkGray,
                          TextAlign.right,
                          TextOverflow.visible,
                        ),
                      ],
                    ),
                    SizedBox(height: w * 0.01),
                    LinearProgressIndicator(
                      value: progressValue,
                      backgroundColor: AppColors.lightGray,
                      borderRadius: BorderRadius.circular(5),
                      color: color,
                      minHeight: w * 0.015,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// Safely converts numeric values to int.
int _earningsSafeInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

// Dashed line painter for background.
class DashLinePainter extends CustomPainter {
  final double dashWidth;
  final double dashSpace;

  DashLinePainter({this.dashWidth = 5, this.dashSpace = 5});

  @override
  void paint(Canvas canvas, Size size) {
    if (dashWidth <= 0 || dashSpace < 0) return;

    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(size.width, startY), paint);

      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant DashLinePainter oldDelegate) {
    return oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashSpace != dashSpace;
  }
}

// Reusable widget for displaying weekly trip status bar chart.
class TripStatusSectionWeekly extends StatelessWidget {
  final List<Map<String, dynamic>> tripData;

  const TripStatusSectionWeekly({super.key, required this.tripData});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    final maxValue = tripData.fold<int>(0, (max, item) {
      final total =
          _earningsSafeInt(item['completed']) +
          _earningsSafeInt(item['canceled']) +
          _earningsSafeInt(item['denied']);

      return total > max ? total : max;
    });

    final colors = {
      'completed': AppColors.yellow,
      'canceled': AppColors.mediumYellow,
      'denied': AppColors.lightYellow,
    };

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(w * 0.03),
      ),
      child: Padding(
        padding: EdgeInsets.all(w * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppFonts.textPoppins(
              context,
              'Weekly Trip Status',
              w * 0.04,
              FontWeight.w600,
              AppColors.black,
              TextAlign.left,
              TextOverflow.ellipsis,
            ),
            SizedBox(height: w * 0.02),

            Padding(
              padding: EdgeInsets.symmetric(vertical: w * 0.02),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildLegend('Completed', colors['completed']!, w),
                  _buildLegend('Canceled', colors['canceled']!, w),
                  _buildLegend('Denied', colors['denied']!, w),
                ],
              ),
            ),

            SizedBox(height: w * 0.03),

            if (tripData.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No trip data available'),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: tripData.map((data) {
                    final completed = _earningsSafeInt(data['completed']);
                    final canceled = _earningsSafeInt(data['canceled']);
                    final denied = _earningsSafeInt(data['denied']);

                    final chartHeight = w * 0.25;

                    final double scale = maxValue <= 0
                        ? 0
                        : chartHeight / maxValue;

                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: w * 0.02),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: w * 0.1,
                            height: chartHeight,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Positioned.fill(
                                  child: CustomPaint(
                                    painter: DashLinePainter(),
                                  ),
                                ),
                                SizedBox(
                                  width: w * 0.08,
                                  height: chartHeight,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Container(
                                        width: w * 0.08,
                                        height: completed * scale,
                                        decoration: BoxDecoration(
                                          color: colors['completed'],
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: w * 0.08,
                                        height: canceled * scale,
                                        decoration: BoxDecoration(
                                          color: colors['canceled'],
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: w * 0.08,
                                        height: denied * scale,
                                        decoration: BoxDecoration(
                                          color: colors['denied'],
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: w * 0.02),
                          Text(
                            data['day']?.toString() ?? '',
                            style: TextStyle(
                              fontSize: w * 0.03,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(String text, Color color, double w) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.lightGray,
      ),
      padding: EdgeInsets.symmetric(horizontal: w * 0.03, vertical: w * 0.01),
      child: Row(
        children: [
          Container(
            width: w * 0.02,
            height: w * 0.02,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: color,
            ),
          ),
          SizedBox(width: w * 0.01),
          Text(
            text,
            style: TextStyle(
              fontSize: w * 0.03,
              fontWeight: FontWeight.w500,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}

// Weekly earnings line chart.
class CustomWeeklyEarningsChart extends StatelessWidget {
  final double width;
  final double height;
  final String title;
  final String amount;

  const CustomWeeklyEarningsChart({
    super.key,
    this.width = double.infinity,
    this.height = 200,
    this.title = 'Weekly Earning',
    this.amount = '₹900',
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 3,
          ),
        ],
        borderRadius: BorderRadius.circular(w * 0.03),
      ),
      padding: EdgeInsets.symmetric(horizontal: w * 0.04, vertical: w * 0.02),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppFonts.textPoppins(
                      context,
                      title,
                      w * 0.035,
                      FontWeight.w500,
                      AppColors.darkGray,
                      TextAlign.left,
                      TextOverflow.ellipsis,
                    ),
                    AppFonts.textPoppins(
                      context,
                      amount,
                      w * 0.045,
                      FontWeight.w600,
                      AppColors.black,
                      TextAlign.left,
                      TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.trending_up,
                color: AppColors.primaryRed,
                size: w * 0.06,
              ),
            ],
          ),
          SizedBox(height: w * 0.03),
          Expanded(
            child:
                LineChart(
                      LineChartData(
                        gridData: FlGridData(show: false),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                const days = [
                                  'Mon',
                                  'Tue',
                                  'Wed',
                                  'Thu',
                                  'Fri',
                                  'Sat',
                                ];

                                final index = value.toInt();

                                if (index >= 0 && index < days.length) {
                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: w * 0.02,
                                    ),
                                    child: Text(
                                      days[index],
                                      style: TextStyle(
                                        fontSize: w * 0.03,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  );
                                }

                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: 5,
                        minY: 0,
                        maxY: 1000,
                        lineBarsData: [
                          LineChartBarData(
                            spots: const [
                              FlSpot(0, 200),
                              FlSpot(1, 500),
                              FlSpot(2, 300),
                              FlSpot(3, 800),
                              FlSpot(4, 600),
                              FlSpot(5, 900),
                            ],
                            isCurved: true,
                            color: AppColors.primaryRed,
                            barWidth: 3,
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.primaryRed.withOpacity(0.2),
                                  Colors.white,
                                ],
                              ),
                            ),
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                if (index == 4) {
                                  return FlDotCirclePainter(
                                    radius: 4,
                                    color: AppColors.primaryRed,
                                    strokeWidth: 2,
                                    strokeColor: Colors.white,
                                  );
                                }

                                return FlDotCirclePainter(
                                  radius: 2,
                                  color: AppColors.primaryRed,
                                );
                              },
                            ),
                          ),
                        ],
                        extraLinesData: ExtraLinesData(
                          verticalLines: [
                            VerticalLine(
                              x: 4,
                              color: AppColors.primaryRed.withOpacity(0.5),
                              strokeWidth: 2,
                              dashArray: [5, 5],
                            ),
                          ],
                        ),
                      ),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    )
                    .animate()
                    .fadeIn(duration: 500.ms, curve: Curves.easeInOut)
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1, 1),
                    ),
          ),
        ],
      ),
    );
  }
}

// Recent trip item.
class TripTile extends StatelessWidget {
  final String amount;
  final String time;
  final String location;

  const TripTile({
    super.key,
    required this.amount,
    this.time = 'N/A',
    this.location = 'Unknown location',
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Container(
      margin: EdgeInsets.only(bottom: w * 0.02),
      padding: EdgeInsets.all(w * 0.03),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w * 0.03),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.lightGray,
            radius: w * 0.04,
            child: Icon(
              Icons.directions_car,
              color: AppColors.primaryRed,
              size: w * 0.045,
            ),
          ),
          SizedBox(width: w * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: TextStyle(
                    fontSize: w * 0.035,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: w * 0.005),
                Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: w * 0.03, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: w * 0.04,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}
