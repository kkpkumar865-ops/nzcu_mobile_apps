import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nzcu_user/controller/ride/ride_picker_controller.dart';
import 'package:nzcu_user/utils/with_animations/colors.dart';
import 'package:nzcu_user/utils/with_animations/custom_font.dart';
import 'package:nzcu_user/utils/talker_service.dart';
import 'package:nzcu_user/utils/custom_snackbar.dart';

/// Reusable Schedule Ride Dialog
/// Shows a calendar and time picker for scheduling rides.
/// Updates the RidePickerController.scheduledTime on submit.
class ScheduleRideDialog extends StatelessWidget {
  const ScheduleRideDialog({super.key});

  /// Show the dialog
  static Future<DateTime?> show(BuildContext context) {
    return showDialog<DateTime?>(
      context: context,
      builder: (context) => const ScheduleRideDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    /// Local reactive state using GetX
    final selectedDate = DateTime.now().obs;
    final selectedTime = TimeOfDay.now().obs;
    final dateSelected = true.obs; // Today is already pre-selected
    final timeSelected = false.obs;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Calendar
            Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: AppColors.primaryblue,
                  onPrimary: Colors.white,
                  onSurface: Colors.black,
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryblue,
                  ),
                ),
              ),
              child: Obx(
                () => CalendarDatePicker(
                  initialDate: selectedDate.value,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                  onDateChanged: (d) {
                    selectedDate.value = d;
                    dateSelected.value = true;
                  },
                ),
              ),
            ),
            const Divider(),
            const SizedBox(height: 10),
            // Time Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppFonts.textPoppins(
                  context,
                  "Time",
                  16,
                  FontWeight.w600,
                  AppColors.black,
                  TextAlign.start,
                  TextOverflow.ellipsis,
                ),
                GestureDetector(
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: selectedTime.value,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: AppColors.primaryblue,
                              onPrimary: Colors.white,
                              onSurface: Colors.black,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (t != null) {
                      selectedTime.value = t;
                      timeSelected.value = true;
                    }
                  },
                  child: Obx(
                    () => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: timeSelected.value
                            ? AppColors.primaryblue.withValues(alpha: 0.1)
                            : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(8),
                        border: timeSelected.value
                            ? Border.all(
                                color: AppColors.primaryblue,
                                width: 1.5,
                              )
                            : null,
                      ),
                      child: Text(
                        timeSelected.value
                            ? selectedTime.value.format(context)
                            : "Select Time",
                        style: TextStyle(
                          color: timeSelected.value
                              ? Colors.black
                              : Colors.grey.shade500,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Submit Button — changes color based on selection state
            SizedBox(
              width: double.infinity,
              child: Obx(() {
                final isReady = dateSelected.value && timeSelected.value;
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isReady
                        ? AppColors.primaryblue
                        : Colors.white,
                    foregroundColor: isReady ? Colors.white : Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isReady
                            ? AppColors.primaryblue
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    // Guard: require explicit date & time selection
                    if (!dateSelected.value && !timeSelected.value) {
                      CustomSnackbar.showErrorSnackbar(
                        message:
                            "Please select a date and time to schedule your ride",
                      );
                      return;
                    }
                    if (!dateSelected.value) {
                      CustomSnackbar.showErrorSnackbar(
                        message: "Please select a date for your scheduled ride",
                      );
                      return;
                    }
                    if (!timeSelected.value) {
                      CustomSnackbar.showErrorSnackbar(
                        message: "Please select a time for your scheduled ride",
                      );
                      return;
                    }

                    final dt = DateTime(
                      selectedDate.value.year,
                      selectedDate.value.month,
                      selectedDate.value.day,
                      selectedTime.value.hour,
                      selectedTime.value.minute,
                    );

                    // Validation: must be at least 15 minutes in the future
                    final now = DateTime.now();
                    final isSameDay =
                        selectedDate.value.year == now.year &&
                        selectedDate.value.month == now.month &&
                        selectedDate.value.day == now.day;

                    if (isSameDay) {
                      final difference = dt.difference(now);
                      if (difference.inMinutes < 1) {
                        CustomSnackbar.showErrorSnackbar(
                          message:
                              "Scheduled time must be at least 1 minutes from now",
                        );
                        return;
                      }
                    }

                    // Update Controller
                    final picker = Get.find<RidePickerController>();
                    picker.scheduledTime.value = dt;
                    picker.isScheduled.value = true;

                    // Debug logging
                    TalkerService.instance.info(
                      "📅 SCHEDULE RIDE SELECTED 📅\n"
                      "   • isScheduled: ${picker.isScheduled.value}\n"
                      "   • Selected Date: ${selectedDate.value.day}/${selectedDate.value.month}/${selectedDate.value.year}\n"
                      "   • Selected Time: ${selectedTime.value.format(context)}\n"
                      "   • Full DateTime (Local): $dt\n"
                      "   • Full DateTime (UTC): ${dt.toUtc().toIso8601String()}",
                    );

                    // Return chosen DateTime and close
                    Navigator.pop(context, dt);

                    // Show success notification at the top
                    CustomSnackbar.showSuccessSnackbar(
                      message:
                          "Time set for ${selectedTime.value.format(context)}, and Date set for ${selectedDate.value.day}/${selectedDate.value.month}",
                    );
                  },
                  child: Text(
                    "Submit",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: "Poppins",
                      color: isReady ? Colors.white : Colors.grey.shade500,
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
