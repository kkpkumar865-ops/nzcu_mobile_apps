import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

import 'package:nzcu_driver/utilities/colors/colors.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';
import 'package:nzcu_driver/utilities/widgets/custom_toast.dart';
import 'package:nzcu_driver/services/overlay_service.dart';
import 'package:nzcu_driver/utilities/widgets/custom_camera_screen.dart';

const String _pendingImagePickKey = 'pending_image_pick_source';

class ImageSourcePicker {
  static final ImagePicker _picker = ImagePicker();

  static bool isPickingImage = false;

  static Future<File?> pickImage(
    BuildContext context, {
    int imageQuality = 80,
  }) async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final double width = MediaQuery.of(ctx).size.width;

        return Container(
          margin: EdgeInsets.symmetric(
            horizontal: width * 0.04,
            vertical: width * 0.03,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.only(top: width * 0.03),
                width: width * 0.10,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.mediumGray.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              SizedBox(height: width * 0.04),
              AppFonts.textPoppins(
                ctx,
                'Upload Photo',
                width * 0.045,
                FontWeight.w600,
                AppColors.black,
                TextAlign.center,
                TextOverflow.ellipsis,
              ),
              SizedBox(height: width * 0.01),
              AppFonts.textPoppins(
                ctx,
                'Choose an option',
                width * 0.033,
                FontWeight.w400,
                AppColors.mediumGray,
                TextAlign.center,
                TextOverflow.ellipsis,
              ),
              SizedBox(height: width * 0.05),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.08),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildOption(
                      context: ctx,
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      onTap: () {
                        Navigator.pop(ctx, ImageSource.camera);
                      },
                      width: width,
                    ),
                    _buildOption(
                      context: ctx,
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onTap: () {
                        Navigator.pop(ctx, ImageSource.gallery);
                      },
                      width: width,
                    ),
                  ],
                ),
              ),
              SizedBox(height: width * 0.05),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: width * 0.06),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: width * 0.035),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: AppColors.mediumGray.withOpacity(0.3),
                        ),
                      ),
                    ),
                    child: AppFonts.textPoppins(
                      ctx,
                      'Cancel',
                      width * 0.04,
                      FontWeight.w500,
                      AppColors.mediumGray,
                      TextAlign.center,
                      TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              SizedBox(height: width * 0.05),
            ],
          ),
        );
      },
    );

    if (source == null) return null;

    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();

      if (!status.isGranted) {
        CustomToast.showWarning('Camera permission is required.');
        return null;
      }
    }

    SharedPreferences? prefs;
    bool wasOverlayActive = false;

    isPickingImage = true;

    try {
      prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _pendingImagePickKey,
        source == ImageSource.camera ? 'camera' : 'gallery',
      );

      wasOverlayActive = await FlutterOverlayWindow.isActive();

      if (wasOverlayActive) {
        await OverlayService.instance.hideOverlay();
      }

      File? resultFile;

      if (source == ImageSource.camera) {
        if (!context.mounted) return null;

        resultFile = await Navigator.push<File>(
          context,
          MaterialPageRoute(builder: (_) => const CustomCameraScreen()),
        );
      } else {
        final XFile? pickedImage = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: imageQuality,
          maxWidth: 800,
          maxHeight: 800,
          requestFullMetadata: false,
        );

        if (pickedImage != null) {
          resultFile = File(pickedImage.path);
        }
      }

      return resultFile;
    } catch (e, stackTrace) {
      AppLogger.d('Image picking failed: $e\n$stackTrace');

      CustomToast.showWarning('Failed to pick image. Please try again.');

      return null;
    } finally {
      if (prefs != null) {
        try {
          await prefs.remove(_pendingImagePickKey);
        } catch (e) {
          AppLogger.d('Failed to clear pending image flag: $e');
        }
      }

      isPickingImage = false;

      if (wasOverlayActive) {
        try {
          await OverlayService.instance.showOverlay();
        } catch (e) {
          AppLogger.d('Failed to restore overlay: $e');
        }
      }
    }
  }

  static Future<File?> recoverLostImageIfNeeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final String? pending = prefs.getString(_pendingImagePickKey);

      if (pending == null) return null;

      AppLogger.d('Recovering pending image: $pending');

      await prefs.remove(_pendingImagePickKey);

      try {
        final LostDataResponse response = await _picker.retrieveLostData();

        final XFile? recoveredImage = response.file;

        if (recoveredImage != null) {
          final file = File(recoveredImage.path);

          if (await file.exists()) {
            AppLogger.d('Image recovered: ${file.path}');

            return file;
          }
        }
      } catch (e) {
        AppLogger.d('Lost image recovery failed: $e');
      }

      return await _recoverFromTemporaryDirectory();
    } catch (e, stackTrace) {
      AppLogger.d('Image recovery error: $e\n$stackTrace');

      return null;
    }
  }

  static Future<File?> _recoverFromTemporaryDirectory() async {
    try {
      final Directory tempDirectory = await getTemporaryDirectory();

      if (!await tempDirectory.exists()) return null;

      final files = await tempDirectory
          .list()
          .where((entity) => entity is File)
          .cast<File>()
          .toList();

      final imageFiles = <File>[];

      for (final file in files) {
        final path = file.path.toLowerCase();

        if (path.endsWith('.jpg') || path.endsWith('.jpeg')) {
          imageFiles.add(file);
        }
      }

      if (imageFiles.isEmpty) return null;

      imageFiles.sort(
        (a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()),
      );

      final File newestFile = imageFiles.first;

      final DateTime modifiedAt = await newestFile.lastModified();

      final Duration age = DateTime.now().difference(modifiedAt);

      if (age.isNegative || age > const Duration(minutes: 5)) {
        return null;
      }

      if (await newestFile.exists()) {
        AppLogger.d(
          'Image recovered from temporary directory: ${newestFile.path}',
        );

        return newestFile;
      }
    } catch (e) {
      AppLogger.d('Temporary image recovery failed: $e');
    }

    return null;
  }

  static Widget _buildOption({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required double width,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: [
            Container(
              width: width * 0.17,
              height: width * 0.17,
              decoration: BoxDecoration(
                color: AppColors.primaryRed.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: width * 0.08,
                color: AppColors.primaryRed,
              ),
            ),
            SizedBox(height: width * 0.02),
            AppFonts.textPoppins(
              context,
              label,
              width * 0.035,
              FontWeight.w500,
              AppColors.black,
              TextAlign.center,
              TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
