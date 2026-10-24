import 'dart:async';
import 'package:get/get.dart';

class WaitingTimerController extends GetxController {
  var secondsRemaining = 5.obs;
  Timer? _timer;

  void startTimer() {
    _timer?.cancel();
    secondsRemaining.value = 5;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value > 0) {
        secondsRemaining.value--;
      } else {
        timer.cancel();
      }
    });
  }

  void resetTimer() {
    startTimer();
  }

  void ensureTimerRunning() {
    if (_timer == null || !_timer!.isActive) {
      startTimer();
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
