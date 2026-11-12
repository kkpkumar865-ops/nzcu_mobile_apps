import 'package:flutter/material.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';

class QrCodeScreen extends StatelessWidget {
  const QrCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: w * 0.2),
            Image.asset(
              'assets/images/logo2.png',
              height: w * 0.3,
              width: w * 0.5,
            ),
            SizedBox(height: w * 0.08),
            Image.asset('assets/icons/qr1.png', height: w * 0.8, width: w),
            Padding(
              padding: EdgeInsets.symmetric(vertical: w * 0.02),
              child: AppFonts.textPoppins(
                context,
                'Scan your QR Code',
                w * 0.048,
                FontWeight.w600,
                AppColors.black,
                TextAlign.left,
                TextOverflow.visible,
              ),
            ),
            SizedBox(height: w * 0.01),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.04),
              child: AppFonts.textPoppins(
                context,
                'Show your QR code to the user. They can scan and pay instantly.',
                w * 0.04,
                FontWeight.w400,
                AppColors.mediumGray,
                TextAlign.center,
                TextOverflow.visible,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
