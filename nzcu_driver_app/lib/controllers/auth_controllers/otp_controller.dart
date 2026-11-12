import 'dart:async';

import 'package:get/get.dart';
import 'package:nzcu_driver/controllers/auth_controllers/login.controller.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class OtpController extends GetxController {
  late final LoginController loginController;

  final RxInt secondsRemaining = 29.obs;
  final RxBool isResending = false.obs;

  Timer? _timer;

  @override
  void onInit() {
    super.onInit();

    loginController = Get.isRegistered<LoginController>()
        ? Get.find<LoginController>()
        : Get.put(LoginController());
  }

  void startTimer() {
    _timer?.cancel();

    secondsRemaining.value = 29;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value > 0) {
        secondsRemaining.value--;
      } else {
        timer.cancel();
        _timer = null;
      }
    });
  }

  Future<void> resendCode({required String phoneNumber}) async {
    if (isResending.value || secondsRemaining.value > 0) {
      return;
    }

    isResending.value = true;

    try {
      AppLogger.d('Resending OTP...');

      await Future.sync(() => loginController.sendOtp(phoneNumber));

      startTimer();

      AppLogger.d('OTP resend completed');
    } catch (e) {
      AppLogger.d('OTP resend error: $e');
    } finally {
      isResending.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    _timer = null;

    super.onClose();
  }
}
