import 'package:get/get.dart';

/// Manages loading states for individual buttons.
///
/// Each button has its own reactive loading state,
/// identified by a unique buttonId.
class ButtonStateManager {
  ButtonStateManager._();

  static final RxMap<String, RxBool> _loadingStates = <String, RxBool>{}.obs;

  /// Returns the existing loading state or creates a new one.
  static RxBool watchLoading(String buttonId) {
    return _loadingStates.putIfAbsent(buttonId, () => false.obs);
  }

  /// Updates the loading state of a button.
  static void setLoading(String buttonId, bool isLoading) {
    watchLoading(buttonId).value = isLoading;
  }

  /// Checks whether a button is currently loading.
  static bool isLoading(String buttonId) {
    return _loadingStates[buttonId]?.value ?? false;
  }

  /// Removes the loading state of a specific button.
  static void clearState(String buttonId) {
    _loadingStates.remove(buttonId);
  }

  /// Removes all button loading states.
  static void clearAllStates() {
    _loadingStates.clear();
  }
}
