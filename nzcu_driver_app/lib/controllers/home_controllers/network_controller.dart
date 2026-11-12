
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'package:nzcu_driver/services/apiservices/socket_manager.dart';
import 'package:nzcu_driver/utilities/widgets/app_logger.dart';

class NetworkController extends GetxController {
  final RxBool isOnline = true.obs;

  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  Timer? _reconnectTimer;

  bool _isClosed = false;

  @override
  void onInit() {
    super.onInit();

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateConnectionStatus,
      onError: (error) {
        AppLogger.d(
          'NetworkController: Connectivity stream error: $error',
        );
      },
    );

    _initConnectivity();
  }

  @override
  void onClose() {
    _isClosed = true;

    _reconnectTimer?.cancel();
    _connectivitySubscription?.cancel();

    super.onClose();
  }

  Future<void> _initConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();

      if (!_isClosed) {
        _updateConnectionStatus(results);
      }
    } catch (e) {
      AppLogger.d(
        'NetworkController: Error checking connectivity: $e',
      );
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    if (_isClosed) return;

    final bool hasConnection = results.any(
      (result) => result != ConnectivityResult.none,
    );

    final bool wasOnline = isOnline.value;

    isOnline.value = hasConnection;

    AppLogger.d(
      'NetworkController: Connection status: $hasConnection ($results)',
    );

    if (!wasOnline && hasConnection) {
      AppLogger.d(
        'NetworkController: Internet restored. Scheduling socket reconnect.',
      );

      _scheduleSocketReconnect();
    } else if (wasOnline && !hasConnection) {
      _reconnectTimer?.cancel();
    }
  }

  void _scheduleSocketReconnect() {
    _reconnectTimer?.cancel();

    _reconnectTimer = Timer(
      const Duration(seconds: 2),
      () {
        if (_isClosed || !isOnline.value) return;

        try {
          SocketManager().forceReconnect();
        } catch (e) {
          AppLogger.d(
            'NetworkController: Socket reconnect error: $e',
          );
        }
      },
    );
  }
}