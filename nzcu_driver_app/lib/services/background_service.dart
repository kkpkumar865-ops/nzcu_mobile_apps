/// All methods are no-ops.
class BackgroundService {
  static Future<void> initializeService() async {}
  static Future<void> start() async {}
  static void stop() {}
  static void notifyOnline({
    required String vehicleType,
    required String vehicleId,
    String? vehicleSubType,
    String? vehicleImage,
    String? fleetId,
  }) {}
  static void notifyAppState(String state) {}
  static void sendHeartbeat() {}
}
