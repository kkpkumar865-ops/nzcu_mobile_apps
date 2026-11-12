import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFormFields {
  // Common Border
  static OutlineInputBorder _border({
    required double radius,
    required Color color,
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  // Common Text Style
  static TextStyle _textStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
  }) {
    return GoogleFonts.lexendDeca(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  // Common Text Field
  static Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required double width,
    required double? height,
    required double screenWidth,
    required double fontSize,
    required double borderRadius,
    required FontWeight fontWeight,
    required Color textColor,
    required Color hintColor,
    required Color borderColor,
    required bool autofocus,
    required bool readOnly,
    required bool enabled,
    required bool filled,
    required Color? fillColor,
    required int maxLines,
    required int? maxLength,
    required TextInputType keyboardType,
    required FocusNode? focusNode,
    required Widget? prefixIcon,
    required Widget? suffixIcon,
    required String? Function(String?)? validator,
    required Function(String)? onChanged,
    required Function(String)? onSubmitted,
    required VoidCallback? onClicked,
    required double cursorHeight,
    required Color cursorColor,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: TextFormField(
        controller: controller,
        cursorHeight: cursorHeight,
        cursorColor: cursorColor,
        focusNode: focusNode,
        readOnly: readOnly,
        enabled: enabled,
        validator: validator,
        autofocus: autofocus,
        onTap: onClicked,
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
        inputFormatters: inputFormatters,
        style: _textStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: textColor,
        ),
        keyboardType: keyboardType,
        maxLines: maxLines,
        maxLength: maxLength,
        decoration: InputDecoration(
          isDense: true,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          fillColor: fillColor,
          filled: filled,
          counterText: '',
          contentPadding: EdgeInsets.symmetric(
            horizontal: screenWidth * 0.020,
            vertical: screenWidth * 0.035,
          ),
          hintText: hintText,
          hintStyle: _textStyle(
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: hintColor,
          ),
          enabledBorder: _border(radius: borderRadius, color: borderColor),
          border: _border(radius: borderRadius, color: borderColor),
          focusedBorder: _border(radius: borderRadius, color: borderColor),
          errorBorder: _border(radius: borderRadius, color: Colors.grey),
        ),
      ),
    );
  }

  // Text Field with Disabled Styling
  static Widget custTextFormOther2({
    required BuildContext context,
    required String hintText,
    required TextEditingController controller,
    String? Function(String?)? validator,
    Function(String)? onChanged,
    Function(String)? onSubmitted,
    VoidCallback? onClicked,
    int maxLines = 1,
    int? maxLength,
    Widget? prefixIcon,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    bool autofocus = false,
    bool readOnly = false,
    bool enabled = true,
    FocusNode? focusNode,
    double? borderRadius,
    Color? borderColor,
    Color? hintColor,
    Color? textColor,
    FontWeight fontWeight = FontWeight.w500,
    double? fontSize,
    bool filled = false,
    Color? fillColor,
    double? width,
    double? height,
  }) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    final bool isDisabled = !enabled;

    return _buildTextField(
      controller: controller,
      hintText: hintText,
      width: width ?? double.infinity,
      height: height,
      screenWidth: screenWidth,
      fontSize: fontSize ?? screenWidth * 0.040,
      borderRadius: borderRadius ?? screenWidth * 0.020,
      fontWeight: fontWeight,
      textColor: isDisabled
          ? Colors.grey.shade600
          : (textColor ?? Colors.black87),
      hintColor: isDisabled
          ? Colors.grey.shade500
          : (hintColor ?? Colors.grey.shade400),
      borderColor: isDisabled
          ? Colors.grey.shade300
          : (borderColor ?? Colors.grey),
      autofocus: autofocus,
      readOnly: readOnly || isDisabled,
      enabled: true,
      filled: filled || isDisabled,
      fillColor: isDisabled ? (fillColor ?? Colors.grey.shade200) : fillColor,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      focusNode: focusNode,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      validator: validator,
      onChanged: isDisabled ? null : onChanged,
      onSubmitted: isDisabled ? null : onSubmitted,
      onClicked: isDisabled ? null : onClicked,
      cursorHeight: screenHeight * 0.025,
      cursorColor: isDisabled ? Colors.transparent : Colors.grey,
    );
  }

  // Normal Text Field
  static Widget custTextFormOther({
    required BuildContext context,
    required String hintText,
    required TextEditingController controller,
    String? Function(String?)? validator,
    Function(String)? onChanged,
    Function(String)? onSubmitted,
    VoidCallback? onClicked,
    int maxLines = 1,
    int? maxLength,
    Widget? prefixIcon,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    bool autofocus = false,
    bool readOnly = false,
    FocusNode? focusNode,
    double? borderRadius,
    Color? borderColor,
    Color? hintColor,
    Color? textColor,
    FontWeight fontWeight = FontWeight.w500,
    double? fontSize,
    bool filled = false,
    Color? fillColor,
    double? width,
    double? height,
    bool? enabled,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return _buildTextField(
      controller: controller,
      hintText: hintText,
      width: width ?? double.infinity,
      height: height,
      screenWidth: screenWidth,
      fontSize: fontSize ?? screenWidth * 0.040,
      borderRadius: borderRadius ?? screenWidth * 0.020,
      fontWeight: fontWeight,
      textColor: textColor ?? Colors.black87,
      hintColor: hintColor ?? Colors.grey.shade400,
      borderColor: borderColor ?? Colors.grey,
      autofocus: autofocus,
      readOnly: readOnly,
      enabled: enabled ?? true,
      filled: filled,
      fillColor: fillColor,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      focusNode: focusNode,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      validator: validator,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onClicked: onClicked,
      cursorHeight: screenHeight * 0.025,
      cursorColor: Colors.grey,
      inputFormatters: inputFormatters,
    );
  }

  // Advanced Text Field
  static Widget custTextFormOther3({
    required BuildContext context,
    required String hintText,
    required TextEditingController controller,
    String? Function(String?)? validator,
    Function(String)? onChanged,
    Function(String)? onSubmitted,
    VoidCallback? onClicked,
    VoidCallback? onEditingComplete,
    Function(PointerDownEvent)? onTapOutside,
    int maxLines = 1,
    int? minLines,
    int? maxLength,
    MaxLengthEnforcement? maxLengthEnforcement,
    Widget? prefixIcon,
    Widget? suffixIcon,
    Widget? prefix,
    Widget? suffix,
    BoxConstraints? prefixIconConstraints,
    BoxConstraints? suffixIconConstraints,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    bool autofocus = false,
    bool readOnly = false,
    bool enabled = true,
    bool obscureText = false,
    bool enableSuggestions = true,
    bool autocorrect = true,
    bool enableIMEPersonalizedLearning = true,
    FocusNode? focusNode,
    double? borderRadius,
    Color? borderColor,
    Color? focusedBorderColor,
    Color? errorBorderColor,
    Color? disabledBorderColor,
    Color? hintColor,
    Color? textColor,
    Color? cursorColor,
    Color? backgroundColor,
    FontWeight fontWeight = FontWeight.w500,
    double? fontSize,
    bool filled = false,
    Color? fillColor,
    double? width,
    double? height,
    EdgeInsetsGeometry? contentPadding,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextAlign textAlign = TextAlign.start,
    TextAlignVertical? textAlignVertical,
    StrutStyle? strutStyle,
    TextDirection? textDirection,
    bool showCursor = true,
    double cursorWidth = 2.0,
    double? cursorHeight,
    Radius? cursorRadius,
    SmartDashesType? smartDashesType,
    SmartQuotesType? smartQuotesType,
    List<TextInputFormatter>? inputFormatters,
    ScrollPhysics? scrollPhysics,
    EdgeInsets scrollPadding = const EdgeInsets.all(20.0),
    DragStartBehavior dragStartBehavior = DragStartBehavior.start,
    bool enableInteractiveSelection = true,
    Widget? Function(
      BuildContext, {
      required int currentLength,
      required bool isFocused,
      required int? maxLength,
    })?
    buildCounter,
    String? restorationId,
    MouseCursor? mouseCursor,
    void Function()? onAppPrivateCommand,
  }) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    final double finalFontSize = fontSize ?? screenWidth * 0.040;
    final double finalRadius = borderRadius ?? screenWidth * 0.020;

    final Color finalBorderColor = borderColor ?? Colors.grey;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        readOnly: readOnly,
        enabled: enabled,
        validator: validator,
        autofocus: autofocus,
        obscureText: obscureText,
        autocorrect: autocorrect,
        enableSuggestions: enableSuggestions,
        enableIMEPersonalizedLearning: enableIMEPersonalizedLearning,
        onTap: onClicked,
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
        onEditingComplete: onEditingComplete,
        onTapOutside: onTapOutside,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        maxLengthEnforcement: maxLengthEnforcement,
        cursorWidth: cursorWidth,
        cursorHeight: cursorHeight ?? screenHeight * 0.025,
        cursorColor: cursorColor ?? Colors.grey,
        cursorRadius: cursorRadius,
        showCursor: showCursor,
        textCapitalization: textCapitalization,
        textAlign: textAlign,
        textAlignVertical: textAlignVertical,
        strutStyle: strutStyle,
        textDirection: textDirection,
        smartDashesType: smartDashesType,
        smartQuotesType: smartQuotesType,
        inputFormatters: inputFormatters,
        scrollPhysics: scrollPhysics,
        scrollPadding: scrollPadding,
        dragStartBehavior: dragStartBehavior,
        enableInteractiveSelection: enableInteractiveSelection,
        buildCounter: buildCounter,
        restorationId: restorationId,
        mouseCursor: mouseCursor,
        style: _textStyle(
          fontSize: finalFontSize,
          fontWeight: fontWeight,
          color: textColor ?? Colors.black87,
        ),
        decoration: InputDecoration(
          isDense: true,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefix: prefix,
          suffix: suffix,
          prefixIconConstraints: prefixIconConstraints,
          suffixIconConstraints: suffixIconConstraints,
          fillColor: fillColor ?? backgroundColor,
          filled: filled,
          counterText: '',
          contentPadding:
              contentPadding ??
              EdgeInsets.symmetric(
                horizontal: screenWidth * 0.020,
                vertical: screenWidth * 0.035,
              ),
          hintText: hintText,
          hintStyle: _textStyle(
            fontSize: finalFontSize,
            fontWeight: fontWeight,
            color: hintColor ?? Colors.grey.shade400,
          ),
          hintMaxLines: 1,
          hintTextDirection: textDirection,
          errorStyle: GoogleFonts.lexendDeca(
            fontSize: screenWidth * 0.030,
            color: Colors.red.shade700,
          ),
          errorMaxLines: 3,
          floatingLabelBehavior: FloatingLabelBehavior.never,
          alignLabelWithHint: false,
          enabledBorder: _border(radius: finalRadius, color: finalBorderColor),
          border: _border(radius: finalRadius, color: finalBorderColor),
          focusedBorder: _border(
            radius: finalRadius,
            color: focusedBorderColor ?? borderColor ?? Colors.blue,
            width: 1.5,
          ),
          errorBorder: _border(
            radius: finalRadius,
            color: errorBorderColor ?? Colors.red,
          ),
          focusedErrorBorder: _border(
            radius: finalRadius,
            color: errorBorderColor ?? Colors.red,
            width: 1.5,
          ),
          disabledBorder: _border(
            radius: finalRadius,
            color: disabledBorderColor ?? Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
