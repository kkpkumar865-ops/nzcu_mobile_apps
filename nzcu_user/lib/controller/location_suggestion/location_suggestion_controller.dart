import 'dart:async';
import 'package:get/get.dart';
import 'package:nzcu_user/services/location_suggestion/location_suggestion_service.dart';


class LocationSuggestionController extends GetxController {
  final LocationSuggestionService _service = LocationSuggestionService();

  var suggestions = <dynamic>[].obs;
  var isLoading = false.obs;

  // To store selected coordinates
  var selectedLat = 0.0.obs;
  var selectedLng = 0.0.obs;

  Timer? _debounce;

  void onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) {
        fetchSuggestions(query);
      } else {
        suggestions.clear();
      }
    });
  }

  Future<void> fetchSuggestions(String input) async {
    isLoading.value = true;
    try {
      final result = await _service.getSuggestions(input);
      suggestions.value = result;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectSuggestion(
    dynamic suggestion,
    Function(String, double, double) onSelected,
  ) async {
    final placeId = suggestion['place_id'];
    final description = suggestion['description'];

    isLoading.value = true;
    final details = await _service.getPlaceDetails(placeId);
    isLoading.value = false;

    if (details != null) {
      selectedLat.value = details['lat']!;
      selectedLng.value = details['lng']!;
      onSelected(description, selectedLat.value, selectedLng.value);
    }
    suggestions.clear();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }
}
