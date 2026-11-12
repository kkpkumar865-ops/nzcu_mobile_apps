import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../colors/colors.dart';

class AppButtons {
  // Common Button Content
  static Widget _buttonContent({
    required String text,
    required Color textColor,
    required double fontSize,
    required FontWeight fontWeight,
    required Color loaderColor,
    required bool isLoading,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    if (isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(color: loaderColor, strokeWidth: 2),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (prefixIcon != null) ...[prefixIcon, const SizedBox(width: 8)],
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: textColor,
          ),
        ),
        if (suffixIcon != null) ...[const SizedBox(width: 8), suffixIcon],
      ],
    );
  }

  // Solid Button
  static Widget solid({
    required BuildContext context,
    required String text,
    required VoidCallback onClicked,
    bool isLoading = false,
    bool isFullWidth = false,
    Widget? prefixIcon,
    Widget? suffixIcon,
    Color backgroundColor = AppColors.primaryblue,
    Color textColor = AppColors.white,
    double height = 48.0,
    double? width,
    double fontSize = 16.0,
    FontWeight fontWeight = FontWeight.w600,
    double radius = 8.0,
    EdgeInsetsGeometry? padding,
  }) {
    return SizedBox(
      width: isFullWidth ? double.infinity : width,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isLoading
              ? backgroundColor.withValues(alpha: 0.3)
              : backgroundColor,
          padding: padding,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        onPressed: isLoading ? null : onClicked,
        child: _buttonContent(
          text: text,
          textColor: textColor,
          fontSize: fontSize,
          fontWeight: fontWeight,
          loaderColor: textColor,
          isLoading: isLoading,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }

  // Solid Button with Enable / Disable Support
  static Widget solid2({
    required BuildContext context,
    required String text,
    required VoidCallback onClicked,
    bool isButtonEnabled = true,
    bool isLoading = false,
    bool isFullWidth = false,
    Widget? prefixIcon,
    Widget? suffixIcon,
    Color backgroundColor = AppColors.primaryRed,
    Color textColor = AppColors.white,
    Color disabledBackgroundColor = AppColors.lightGray,
    Color disabledTextColor = AppColors.darkGray,
    double height = 48.0,
    double? width,
    double fontSize = 16.0,
    FontWeight fontWeight = FontWeight.w600,
    double radius = 8.0,
    EdgeInsetsGeometry? padding,
  }) {
    final bool buttonEnabled = isButtonEnabled && !isLoading;

    final Color finalBackgroundColor = buttonEnabled
        ? backgroundColor
        : disabledBackgroundColor;

    final Color finalTextColor = buttonEnabled ? textColor : disabledTextColor;

    return SizedBox(
      width: isFullWidth ? double.infinity : width,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: finalBackgroundColor,
          padding: padding,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
        onPressed: buttonEnabled ? onClicked : null,
        child: _buttonContent(
          text: text,
          textColor: finalTextColor,
          fontSize: fontSize,
          fontWeight: fontWeight,
          loaderColor: textColor,
          isLoading: isLoading,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }

  // Outlined Button
  static Widget outlined({
    required BuildContext context,
    required String text,
    required VoidCallback onClicked,
    bool isLoading = false,
    bool isFullWidth = false,
    Widget? prefixIcon,
    Widget? suffixIcon,
    Color borderColor = AppColors.primaryRed,
    Color textColor = AppColors.primaryRed,
    Color backgroundColor = Colors.transparent,
    double height = 48.0,
    double? width,
    double fontSize = 16.0,
    FontWeight fontWeight = FontWeight.w600,
    double radius = 8.0,
    EdgeInsetsGeometry? padding,
  }) {
    return SizedBox(
      width: isFullWidth ? double.infinity : width,
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          padding: padding,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: BorderSide(color: borderColor, width: 1),
          ),
        ),
        onPressed: isLoading ? null : onClicked,
        child: _buttonContent(
          text: text,
          textColor: textColor,
          fontSize: fontSize,
          fontWeight: fontWeight,
          loaderColor: borderColor,
          isLoading: isLoading,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}
