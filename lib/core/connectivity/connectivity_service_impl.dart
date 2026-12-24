import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

import '../config/app_config.dart';
import 'connection_status.dart';
import 'connectivity_service.dart';

class ConnectivityServiceImpl implements ConnectivityService {
  ConnectivityServiceImpl({InternetConnection? internetConnection})
    : _internetConnection =
          internetConnection ??
          InternetConnection.createInstance(
            // The default checks ask third-party sites, which can be slow or
            // blocked while our own API is reachable. Any one success counts.
            customCheckOptions: <InternetCheckOption>[
              InternetCheckOption(
                uri: Uri.parse('${AppConfig.apiBaseUrl}/health'),
                timeout: const Duration(seconds: 10),
              ),
            ],
          );

  final InternetConnection _internetConnection;

  @override
  Stream<ConnectionStatus> watchStatus() {
    return _internetConnection.onStatusChange.map(_mapStatus);
  }

  @override
  Future<ConnectionStatus> currentStatus() async {
    final bool hasInternetAccess = await _internetConnection.hasInternetAccess;
    return hasInternetAccess
        ? ConnectionStatus.connected
        : ConnectionStatus.disconnected;
  }

  ConnectionStatus _mapStatus(InternetStatus status) {
    return status == InternetStatus.connected
        ? ConnectionStatus.connected
        : ConnectionStatus.disconnected;
  }
}
