import 'package:get/get.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class StepperController extends GetxController {
  final RxInt activeStep = 0.obs;
  final RxBool shouldRestoreOtp = false.obs;

  final List<String> stepNames = [
    'Going to Pickup',
    'Arrived at Pickup',
    'Trip Started',
    'Trip Completed',
  ];

  int get lastStep => stepNames.length - 1;

  String get currentStepName => stepNames[activeStep.value];

  void reachStep(int index) {
    if (index < 0 || index > lastStep) return;

    activeStep.value = index;

    AppLogger.d('[RIDE_FLOW] Stepper reachStep($index) → $currentStepName');
  }

  void nextStep() {
    if (activeStep.value >= lastStep) return;

    activeStep.value++;

    AppLogger.d(
      '[RIDE_FLOW] Stepper nextStep → ${activeStep.value} '
      '($currentStepName)',
    );
  }

  void previousStep() {
    if (activeStep.value <= 0) return;

    activeStep.value--;
  }

  void resetSteps() {
    activeStep.value = 0;

    AppLogger.d('[RIDE_FLOW] Stepper resetSteps → 0');
  }

  /// Signals ArrivingClient to restore the OTP screen.
  /// Toggles the value so ever() can detect repeated signals.
  void signalOtpRestore() {
    shouldRestoreOtp.toggle();
  }
}

class DriverFormController extends GetxController {
  final RxInt activeStep = 0.obs;

  static const int lastStep = 3;

  void reachStep(int index) {
    if (index < 0 || index > lastStep) return;

    activeStep.value = index;
  }

  void nextStep() {
    if (activeStep.value >= lastStep) return;

    activeStep.value++;
  }

  void resetSteps() {
    activeStep.value = 0;
  }
}
