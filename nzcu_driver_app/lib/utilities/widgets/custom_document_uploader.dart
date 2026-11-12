import 'dart:io';
import 'dart:math' as math;

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

import 'package:nzcu_driver/utilities/widgets/app_buttons.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/image_source_picker.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';

class CustomDocumentUploader extends StatefulWidget {
  final String? uploadText;
  final IconData uploadIcon;
  final double height;
  final double? width;
  final Color borderColor;
  final double borderWidth;
  final Color backgroundColor;
  final double borderRadius;
  final bool isCircular;
  final Function(File?)? onImageSelected;
  final bool isImageUploaded;
  final Function()? onClearImage;
  final String? errorText;

  const CustomDocumentUploader({
    super.key,
    this.uploadText,
    this.uploadIcon = Icons.upload,
    this.height = 200.0,
    this.width,
    this.borderColor = const Color(0xFF90A4AE),
    this.borderWidth = 2.0,
    this.backgroundColor = const Color(0xFFFAFAFA),
    this.borderRadius = 8.0,
    this.isCircular = false,
    this.onImageSelected,
    this.isImageUploaded = false,
    this.onClearImage,
    this.errorText,
  });

  @override
  State<CustomDocumentUploader> createState() => _CustomDocumentUploaderState();
}

class _CustomDocumentUploaderState extends State<CustomDocumentUploader> {
  File? _selectedImage;

  @override
  void didUpdateWidget(covariant CustomDocumentUploader oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isImageUploaded && !widget.isImageUploaded) {
      _selectedImage = null;
    }
  }

  Future<void> _pickImage() async {
    try {
      final File? pickedImage = await ImageSourcePicker.pickImage(context);

      if (!mounted || pickedImage == null) return;

      setState(() {
        _selectedImage = pickedImage;
      });

      widget.onImageSelected?.call(pickedImage);
    } catch (e, stackTrace) {
      AppLogger.d('Image picking failed: $e\n$stackTrace');

      if (!mounted) return;

      CustomToast.showError('Failed to pick image. Please try again.');
    }
  }

  void _clearImage() {
    setState(() {
      _selectedImage = null;
    });

    widget.onImageSelected?.call(null);
    widget.onClearImage?.call();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    double effectiveWidth = widget.width ?? widget.height;
    double effectiveHeight = widget.height;
    double effectiveRadius = widget.borderRadius;

    if (widget.isCircular) {
      final double side = math.min(effectiveWidth, effectiveHeight);

      effectiveWidth = side;
      effectiveHeight = side;
      effectiveRadius = side / 2;
    }

    final bool showImage = _selectedImage != null || widget.isImageUploaded;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenWidth * 0.03),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: effectiveWidth,
            height: effectiveHeight,
            child: DottedBorder(
              options: RoundedRectDottedBorderOptions(
                radius: Radius.circular(effectiveRadius),
                color: widget.borderColor,
                strokeWidth: widget.borderWidth,
                dashPattern: const [6, 2],
                padding: EdgeInsets.zero,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: widget.backgroundColor,
                  borderRadius: BorderRadius.circular(effectiveRadius),
                ),
                child: !showImage
                    ? Center(
                        child: AppButtons.solid(
                          context: context,
                          text: widget.uploadText ?? 'Upload',
                          onClicked: _pickImage,
                          prefixIcon: Icon(
                            widget.uploadIcon,
                            color: AppColors.white,
                            size: screenWidth * 0.05,
                          ),
                          width: screenWidth * 0.3,
                          height: screenWidth * 0.1,
                          backgroundColor: AppColors.black,
                          textColor: AppColors.white,
                          fontSize: screenWidth * 0.04,
                          radius: screenWidth * 0.1,
                          fontWeight: FontWeight.w500,
                          padding: EdgeInsets.zero,
                        ),
                      )
                    : Stack(
                        children: [
                          Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                effectiveRadius,
                              ),
                              child: _selectedImage != null
                                  ? Image.file(
                                      _selectedImage!,
                                      width: effectiveWidth,
                                      height: effectiveHeight,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      width: effectiveWidth,
                                      height: effectiveHeight,
                                      color: widget.backgroundColor,
                                      child: Icon(
                                        Icons.image,
                                        size: screenWidth * 0.1,
                                        color: AppColors.mediumGray,
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: _clearImage,
                              child: Container(
                                padding: EdgeInsets.all(screenWidth * 0.01),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: AppColors.white,
                                  size: screenWidth * 0.04,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          if (widget.errorText != null && widget.errorText!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                widget.errorText!,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
