
import 'package:flutter/material.dart';
import 'package:nzcu_driver/utilities/colors/colors.dart';

class ForceUpdateDialog extends StatelessWidget {
  final bool isForceUpdate;
  final String message;
  final VoidCallback onUpdateTap;

  const ForceUpdateDialog({
    super.key,
    required this.isForceUpdate,
    required this.message,
    required this.onUpdateTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final horizontalPadding = width * 0.06;
    final buttonPadding = width * 0.035;

    final primaryColor = AppColors.primaryblue;

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );

    final textStyle = TextStyle(
      fontFamily: 'Poppins',
      fontSize: width * 0.04,
      fontWeight: FontWeight.w500,
    );

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.system_update_rounded,
                size: width * 0.15,
                color: primaryColor,
              ),

              SizedBox(height: width * 0.04),

              Text(
                isForceUpdate
                    ? 'Update Required'
                    : 'Update Available',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: width * 0.05,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),

              SizedBox(height: width * 0.02),

              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Rubik',
                  fontSize: width * 0.035,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mediumGray,
                ),
              ),

              SizedBox(height: width * 0.06),

              Row(
                children: [
                  if (!isForceUpdate) ...[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryColor,
                          side: BorderSide(
                            color: primaryColor,
                          ),
                          shape: buttonShape,
                          padding: EdgeInsets.symmetric(
                            vertical: buttonPadding,
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          'Later',
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: width * 0.04),
                  ],

                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: buttonShape,
                        padding: EdgeInsets.symmetric(
                          vertical: buttonPadding,
                        ),
                      ),
                      onPressed: onUpdateTap,
                      child: Text(
                        'Update',
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
