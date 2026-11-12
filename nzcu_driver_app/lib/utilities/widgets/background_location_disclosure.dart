import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nzcu_driver/utilities/widgets/custom_font.dart';

class BackgroundLocationDisclosure {
  static const String _disclosureShownKey = 'bg_location_disclosure_shown';

  static Future<bool> showIfNeededAndRequest(BuildContext context) async {
    if (!Platform.isAndroid) {
      final status = await Permission.locationAlways.request();
      return status.isGranted;
    }

    final prefs = await SharedPreferences.getInstance();
    final alreadyShown = prefs.getBool(_disclosureShownKey) ?? false;

    if (!alreadyShown) {
      if (!context.mounted) return false;

      final userAcknowledged = await _showDisclosureDialog(context);

      if (!userAcknowledged) return false;

      await prefs.setBool(_disclosureShownKey, true);
    }

    final status = await Permission.locationAlways.request();

    return status.isGranted;
  }

  static Future<bool> isAlreadyGranted() async {
    return Permission.locationAlways.isGranted;
  }

  static Future<bool> _showDisclosureDialog(BuildContext context) async {
    final width = MediaQuery.sizeOf(context).width;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child:
              Container(
                    width: width * 0.92,
                    padding: EdgeInsets.all(width * 0.06),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 24,
                          spreadRadius: 4,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                                width: width * 0.18,
                                height: width * 0.18,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF1565C0),
                                      Color(0xFF42A5F5),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    width * 0.05,
                                  ),
                                ),
                                child: Icon(
                                  Icons.my_location_rounded,
                                  color: Colors.white,
                                  size: width * 0.10,
                                ),
                              )
                              .animate()
                              .scale(
                                begin: const Offset(0.7, 0.7),
                                end: const Offset(1, 1),
                                duration: 500.ms,
                                curve: Curves.easeOutBack,
                              )
                              .fadeIn(duration: 400.ms),

                          SizedBox(height: width * 0.04),

                          AppFonts.textPoppins(
                            ctx,
                            'Location Used in Background',
                            width * 0.046,
                            FontWeight.w700,
                            const Color(0xFF1A1A2E),
                            TextAlign.center,
                            TextOverflow.visible,
                          ),

                          SizedBox(height: width * 0.03),

                          Container(
                            padding: EdgeInsets.all(width * 0.04),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F4FF),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(
                                  0xFF1565C0,
                                ).withValues(alpha: 0.2),
                              ),
                            ),
                            child: AppFonts.textPoppins(
                              ctx,
                              'NZCU Driver collects your location data even when '
                              'the app is closed or not in use.\n\n'
                              'This is used to:\n'
                              '• Share your real-time position with passengers\n'
                              '• Assign you the nearest ride requests\n'
                              '• Keep the dispatch system updated while you are on duty\n\n'
                              'Location collection only runs while you are online '
                              '(on duty) and stops immediately when you go offline.',
                              width * 0.032,
                              FontWeight.w400,
                              const Color(0xFF37474F),
                              TextAlign.left,
                              TextOverflow.visible,
                              maxLines: 20,
                            ),
                          ),

                          SizedBox(height: width * 0.03),

                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: width * 0.04,
                                color: Colors.grey,
                              ),
                              SizedBox(width: width * 0.02),
                              Expanded(
                                child: AppFonts.textPoppins(
                                  ctx,
                                  'You can change this at any time in App Settings.',
                                  width * 0.028,
                                  FontWeight.w400,
                                  Colors.grey.shade600,
                                  TextAlign.left,
                                  TextOverflow.visible,
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: width * 0.05),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1565C0),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  vertical: width * 0.038,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                              child: AppFonts.textPoppins(
                                ctx,
                                'I Understand — Continue',
                                width * 0.038,
                                FontWeight.w600,
                                Colors.white,
                                TextAlign.center,
                                TextOverflow.visible,
                              ),
                            ),
                          ),

                          SizedBox(height: width * 0.025),

                          SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  vertical: width * 0.03,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: AppFonts.textPoppins(
                                ctx,
                                'Not Now',
                                width * 0.036,
                                FontWeight.w500,
                                Colors.grey.shade600,
                                TextAlign.center,
                                TextOverflow.visible,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .animate()
                  .scale(
                    begin: const Offset(0.85, 0.85),
                    end: const Offset(1, 1),
                    duration: 400.ms,
                    curve: Curves.easeOutBack,
                  )
                  .fadeIn(duration: 300.ms),
        );
      },
    );

    return result ?? false;
  }
}
