import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nzcu_driver/utilities/colors/colors_list.dart';

class CustomImages {
  static Widget images(
    String imagePath,
    double width,
    double height, {
    Color? color,
  }) {
    return Image.asset(
      imagePath,
      width: width,
      height: height,
      color: color,
      fit: BoxFit.contain,
    );
  }

  static Widget customCard({
    required BuildContext context,
    Color? backgroundColor,
    double? borderRadius,
    Widget? widget1,
    double? containerWidth,
    double? containerHeight,
    Color? borderColor,
    double? blurRadius,
  }) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: containerWidth ?? screenWidth * 0.4,
      height: containerHeight ?? screenWidth * 0.2,
      decoration: BoxDecoration(
        color: backgroundColor ?? ColorsList.scaffoldColor,
        borderRadius: BorderRadius.circular(borderRadius ?? screenWidth * 0.02),
        boxShadow: [
          BoxShadow(
            color: borderColor ?? Colors.black12,
            spreadRadius: 1,
            blurRadius: blurRadius ?? 6,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: widget1,
    );
  }
}

class CustomNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final String url = imageUrl.trim();

    if (url.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius ?? 0),
        child: _buildErrorWidget(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius ?? 0),
      child: CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) {
          return placeholder ?? _buildPlaceholder();
        },
        errorWidget: (context, url, error) {
          return errorWidget ?? _buildErrorWidget();
        },
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        size: width != null ? width! * 0.6 : 24,
        color: Colors.grey.shade400,
      ),
    );
  }
}
