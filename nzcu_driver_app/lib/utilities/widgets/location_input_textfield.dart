import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';

class LocationInputTextfield extends StatelessWidget {
  final String preffixImage;
  final Color? backgroundColor;
  final String? hintText;
  final double? hintFontSize;
  final double? preffixhorizontalPadding;
  final double? preffixverticalPadding;
  final TextEditingController? address;
  final VoidCallback onPressed;
  final String? additionalImage;
  final bool isEditable;
  final ValueChanged<String>? onChanged;
  final bool showClearButton;
  final VoidCallback? onClear;

  const LocationInputTextfield({
    super.key,
    this.backgroundColor,
    this.hintText,
    this.additionalImage,
    required this.onPressed,
    this.preffixhorizontalPadding,
    this.preffixverticalPadding,
    required this.preffixImage,
    this.hintFontSize,
    this.address,
    this.isEditable = false,
    this.onChanged,
    this.showClearButton = false,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final double borderRadius = width * 0.03;

    OutlineInputBorder buildBorder(double borderWidth) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          color: ColorsList.textfieldBorderColorSe,
          width: borderWidth,
        ),
      );
    }

    return TextFormField(
      controller: address,
      readOnly: !isEditable,
      cursorColor: ColorsList.textColor,
      cursorWidth: 2,
      cursorHeight: width * 0.05,
      onChanged: onChanged,
      onTap: isEditable ? null : onPressed,
      style: GoogleFonts.blinker(
        color: Colors.black,
        fontSize: width * 0.04,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: hintText ?? '',
        hintStyle: GoogleFonts.blinker(
          color: Colors.black54,
          fontSize: hintFontSize ?? width * 0.04,
          fontWeight: FontWeight.w400,
        ),
        border: buildBorder(1.5),
        enabledBorder: buildBorder(1.5),
        focusedBorder: buildBorder(2),
        isCollapsed: true,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          vertical: width * 0.035,
          horizontal: width * 0.04,
        ),
        filled: true,
        fillColor: backgroundColor ?? ColorsList.scaffoldColor,
        prefixIcon: Padding(
          padding: EdgeInsets.only(
            left: preffixhorizontalPadding ?? width * 0.02,
            top: preffixverticalPadding ?? width * 0.04,
            bottom: preffixverticalPadding ?? width * 0.04,
          ),
          child: Image.asset(
            preffixImage,
            width: width * 0.05,
            height: width * 0.05,
            fit: BoxFit.contain,
          ),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: width * 0.12),
        suffixIcon: _buildClearButton(width),
      ),
    );
  }

  Widget? _buildClearButton(double width) {
    if (!showClearButton || address == null) {
      return null;
    }

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: address!,
      builder: (context, value, child) {
        if (value.text.isEmpty) {
          return const SizedBox.shrink();
        }

        return IconButton(
          tooltip: 'Clear',
          icon: Icon(Icons.close, size: width * 0.05, color: Colors.grey),
          onPressed: () {
            address!.clear();
            onClear?.call();
            onChanged?.call('');
          },
        );
      },
    );
  }
}
