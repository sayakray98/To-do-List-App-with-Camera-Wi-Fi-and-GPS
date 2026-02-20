import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  static Stream<String> get connectivityStream =>
      Connectivity().onConnectivityChanged.map((result) {
        if (result.contains(ConnectivityResult.wifi)) {
          return "WiFi Connected";
        } else {
          return "No WiFi";
        }
      });
}
