import 'package:get/get.dart';

class Controllers extends GetxController {
  final RxBool addBankAccoundButtonController = false.obs;
  final RxBool driverStatus = false.obs;

  final RxInt currentTabIndex = 0.obs;
  final RxInt cancelRideReasonIndex = (-1).obs;
  final RxInt arrivingSteps = 0.obs;
  final RxInt selectedCabIndex = (-1).obs;
  final RxInt selectedIndexEarning = (-1).obs;
  final RxInt selectedPaymentIndex = (-1).obs;

  final RxBool checkBox = false.obs;
  final RxBool selectPaymentOnQr = false.obs;
  final RxBool selectPaymentOnCash = false.obs;

  final RxInt selectButtonIndex = 0.obs;
  final RxInt selectRentalHour = 1.obs;
  final RxInt cabIndex = 0.obs;

  final RxBool accepRide = false.obs;

  final RxInt rideExperiencesIndex = (-1).obs;

  final RxBool paymentCashCheck = false.obs;
  final RxBool paymentOtherCheck = false.obs;
  final RxBool maxheightReach = false.obs;

  final RxInt selectedStars = 0.obs;

  void updateStars(int index) {
    if (index < 0 || index >= 5) return;

    selectedStars.value = index + 1;
  }

  void checkBoxUpdate(bool value) {
    checkBox.value = value;
  }
}

class WalletButtonController extends GetxController {
  final RxInt selectedIndex = (-1).obs;

  void selectButton(int index) {
    if (index < 0) return;

    selectedIndex.value = index + 1;
  }

  void resetSelection() {
    selectedIndex.value = 0;
  }
}

class ButtonController extends GetxController {
  final RxInt selectedIndex = 0.obs;
}
