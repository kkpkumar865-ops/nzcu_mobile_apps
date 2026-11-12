import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';

class ConnectionErrorPopup {
  ConnectionErrorPopup._();

  static bool _isShowing = false;

  static void show(
    BuildContext context, {
    String message = 'Please check your internet settings and try again.',
  }) {
    if (!context.mounted || _isShowing) return;

    _isShowing = true;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (dialogContext) {
        final width = MediaQuery.sizeOf(dialogContext).width;

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: _buildDialog(
            context: dialogContext,
            width: width,
            message: message,
          ),
        );
      },
    ).whenComplete(() {
      _isShowing = false;
    });
  }

  static Widget _buildDialog({
    required BuildContext context,
    required double width,
    required String message,
  }) {
    return Container(
          width: width * 0.85,
          padding: EdgeInsets.symmetric(
            vertical: width * 0.08,
            horizontal: width * 0.06,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildConnectionIcon(width),
              SizedBox(height: width * 0.05),

              AppFonts.textPoppins(
                context,
                'Connection Failed',
                width * 0.05,
                FontWeight.w700,
                Colors.black87,
                TextAlign.center,
                TextOverflow.visible,
              ),

              SizedBox(height: width * 0.03),

              AppFonts.textPoppins(
                context,
                message,
                width * 0.035,
                FontWeight.w400,
                Colors.grey,
                TextAlign.center,
                TextOverflow.visible,
                maxLines: 4,
              ),

              SizedBox(height: width * 0.07),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: width * 0.035),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: AppFonts.textPoppins(
                    context,
                    'Okay',
                    width * 0.04,
                    FontWeight.w600,
                    Colors.white,
                    TextAlign.center,
                    TextOverflow.visible,
                  ),
                ),
              ),
            ],
          ),
        )
        .animate()
        .scale(duration: 400.ms, curve: Curves.easeOutBack)
        .fadeIn(duration: 300.ms);
  }

  static Widget _buildConnectionIcon(double width) {
    return Container(
      padding: EdgeInsets.all(width * 0.05),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.wifi_off_rounded, color: Colors.red, size: width * 0.12)
          .animate(
            onPlay: (controller) {
              controller.repeat(reverse: true);
            },
          )
          .scale(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1.1, 1.1),
            duration: 1000.ms,
            curve: Curves.easeInOut,
          ),
    );
  }
}
