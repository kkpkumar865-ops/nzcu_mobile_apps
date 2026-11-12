class VersionHelper {
  /// Compares two semantic version strings (e.g., '1.0.3', '1.2.0').
  /// Returns:
  ///   -1 if [v1] < [v2]
  ///    1 if [v1] > [v2]
  ///    0 if [v1] == [v2]
  static int compare(String v1, String v2) {
    List<String> v1Parts = v1.split('.');
    List<String> v2Parts = v2.split('.');
    int length = v1Parts.length > v2Parts.length
        ? v1Parts.length
        : v2Parts.length;
    for (int i = 0; i < length; i++) {
      int p1 = i < v1Parts.length ? int.tryParse(v1Parts[i]) ?? 0 : 0;
      int p2 = i < v2Parts.length ? int.tryParse(v2Parts[i]) ?? 0 : 0;
      if (p1 < p2) return -1;
      if (p1 > p2) return 1;
    }
    return 0;
  }
}
