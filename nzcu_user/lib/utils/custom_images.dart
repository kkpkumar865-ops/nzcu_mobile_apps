import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/services/api_path.dart';

class CustomImages {
  static String getFullImageUrl(String? path) {
    if (path == null || path.isEmpty) return "";
    if (path.startsWith("http")) return path;
    return "${ApiPath.baseImageUrl}/$path";
  }

  static Widget images(
    String imagePath,
    double width,
    double height, {
    Color? color,
    BoxFit? fit,
  }) {
    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(imagePath, color: color, fit: fit),
    );
  }

  static Widget network(
    String? imagePath,
    double width,
    double height, {
    Color? color,
    BoxFit? fit,
    String? fallbackAssetImage,
    double? loaderSize,
  }) {
    if (imagePath == null || imagePath.isEmpty) {
      if (fallbackAssetImage != null) {
        return SizedBox(
          width: width,
          height: height,
          child: Image.asset(fallbackAssetImage, fit: fit),
        );
      }
      return SizedBox(width: width, height: height, child: Icon(Icons.error));
    }
    return SizedBox(
      width: width,
      height: height,
      child: CachedNetworkImage(
        imageUrl: getFullImageUrl(imagePath),
        color: color,
        fit: fit,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (context, url) {
          final size = loaderSize ?? (width.isFinite ? width * 0.4 : 40.0);
          return Center(
            child: SizedBox(
              width: size,
              height: size,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
        cacheKey: getFullImageUrl(
          imagePath,
        ), // Keep a unique string to prevent reloading
        errorWidget: (context, url, error) => fallbackAssetImage != null
            ? Image.asset(fallbackAssetImage, fit: fit)
            : Container(
                color: Colors.grey.shade200,
                child: const Icon(Icons.error),
              ),
      ),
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
    final w = MediaQuery.of(context).size.width;
    return Container(
      width: containerWidth ?? w * .4,
      height: containerHeight ?? w * .2,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.white,
        borderRadius: BorderRadius.circular(borderRadius ?? w * .02),
        boxShadow: [
          BoxShadow(
            color: borderColor ?? Colors.black12,
            spreadRadius: 1,
            blurRadius: blurRadius ?? 6,
            offset: Offset(0, 0),
          ),
        ],
      ),
      child: widget1,
    );
  }
}
