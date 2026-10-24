import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

import 'with_animations/colors.dart';

/// Custom snackbar system using Flutter's native [OverlayEntry] instead of
/// [Get.snackbar]. This avoids the "No Overlay widget found" crash caused by
/// GetX's broken overlay resolution when a `builder` is used in GetMaterialApp.
class CustomSnackbar {
  static OverlayEntry? _currentEntry;

  /// Internal helper — schedules a top banner after the current frame.
  static void _showTopBanner({required String message, bool isError = false}) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _insertBanner(message: message, isError: isError);
    });
  }

  /// Inserts the banner into the navigator's overlay.
  static void _insertBanner({required String message, bool isError = false}) {
    _dismissCurrent();

    final overlay = Get.key.currentState?.overlay;
    if (overlay == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        final mq = MediaQuery.of(context);
        final w = mq.size.width;
        final topPadding = mq.padding.top;

        return Positioned(
          top: topPadding + w * 0.05,
          left: w * 0.05,
          right: w * 0.05,
          child: Material(
            color: Colors.transparent,
            child: _BannerContent(
              message: message,
              isError: isError,
              onDismiss: () {
                if (entry.mounted) {
                  entry.remove();
                  if (_currentEntry == entry) _currentEntry = null;
                }
              },
            ),
          ),
        );
      },
    );

    _currentEntry = entry;
    overlay.insert(entry);

    // Auto-dismiss after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      if (entry.mounted) {
        entry.remove();
        if (_currentEntry == entry) _currentEntry = null;
      }
    });
  }

  /// Dismiss any currently visible banner.
  static void _dismissCurrent() {
    if (_currentEntry != null && _currentEntry!.mounted) {
      _currentEntry!.remove();
      _currentEntry = null;
    }
  }

  /// Original method, now using the refined Banner style
  static void showRideTopBanner({required String message}) {
    _showTopBanner(message: message, isError: false);
  }

  static void showOtpSnackbar(String otp) {
    _showTopBanner(message: "Your OTP is: $otp", isError: false);
  }

  static void showErrorSnackbar({
    String title = "Error",
    required String message,
  }) {
    _showTopBanner(message: message, isError: true);
  }

  static void showSuccessSnackbar({
    String title = "Success",
    required String message,
  }) {
    _showTopBanner(message: message, isError: false);
  }
}

/// Animated top-banner widget with slide + fade entrance and swipe-to-dismiss.
class _BannerContent extends StatefulWidget {
  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  const _BannerContent({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  @override
  State<_BannerContent> createState() => _BannerContentState();
}

class _BannerContentState extends State<_BannerContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: GestureDetector(
          onTap: widget.onDismiss,
          onVerticalDragEnd: (details) {
            if (details.primaryVelocity != null &&
                details.primaryVelocity! < 0) {
              widget.onDismiss();
            }
          },
          child: Container(
            width: w > 600 ? 500 : double.infinity,
            padding: EdgeInsets.symmetric(
              vertical: w * 0.035,
              horizontal: w * 0.04,
            ),
            decoration: BoxDecoration(
              color: widget.isError
                  ? Colors.redAccent.withOpacity(0.9)
                  : AppColors.primaryblue2,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                widget.message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: w * 0.035,
                  fontWeight: FontWeight.w600,
                  color: widget.isError ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
